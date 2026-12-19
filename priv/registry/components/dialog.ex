defmodule MojaUI.Components.Dialog do
  @moduledoc """
  A window over the page for a focused task, such as a short form.

  Class C: UI SDK's dialog (`import "moja_ui/dialog"`). Strategy: attrs. The
  content stays live, so forms, streams and server updates inside it work while
  it is open (`docs/decisions/M0-01-container-strategy.md`).

      <.dialog id="edit-profile" open={@editing} on_open_change="editing">
        <.dialog_trigger for="edit-profile" variant="outline">Edit profile</.dialog_trigger>
        <.dialog_content for="edit-profile">
          <.dialog_header>
            <.dialog_title for="edit-profile">Edit profile</.dialog_title>
            <.dialog_description for="edit-profile">Save when you are done.</.dialog_description>
          </.dialog_header>
          …
          <.dialog_footer>
            <.dialog_close for="edit-profile"><.button variant="outline">Cancel</.button></.dialog_close>
            <.button type="submit" form="profile-form">Save</.button>
          </.dialog_footer>
        </.dialog_content>
      </.dialog>

  Every part takes `for`, the `id` of its `dialog`. Function components share
  no context, and UI SDK needs a stable server-rendered `id` on every part, so
  each part derives its own from it: `edit-profile-trigger`,
  `edit-profile-content`, `edit-profile-title` and so on.

  `dialog_trigger` renders its own button, styled with the button's `variant`
  and `size` (`button_variants/1`), so that the button has a server-rendered
  `id` (`edit-profile-trigger-button`). UI SDK gives a trigger button without
  an `id` one of its own; the next patch then replaces that button, and focus
  can no longer return to it when the dialog closes. `dialog_close` wraps the
  caller's button, which needs no `id`.

  `dialog_title` is required inside `dialog_content`: UI SDK points the
  content's `aria-labelledby` at it, which gives the dialog its name.
  `dialog_description` is optional and becomes `aria-describedby`.

  ## Opening and closing

  - The person opens it with the trigger, and closes it with Escape, a press on
    the overlay, the close button or a `dialog_close`.
  - The server owns `open`. Changing it opens or closes the dialog without an
    event coming back.
  - `MojaUI.JS.open("#edit-profile")` and `MojaUI.JS.close("#edit-profile")`
    open and close it from any `phx-click`, in the browser only: like a
    server change, they send no `on_open_change`. Use them for a dialog whose
    `open` the server does not track.
  - When the person opens or closes it (the trigger, Escape, the overlay, a
    close button), `on_open_change` receives
    `%{"id" => "edit-profile", "open" => false}`, so the server's state can
    follow. Without `on_open_change` the server is not told.

  ## Keyboard

  Pattern: Dialog (Modal)

  | Key | Action |
  |---|---|
  | `Tab` | Moves focus to the next focusable element inside the dialog; from the last one, to the first |
  | `Shift + Tab` | Moves focus to the previous focusable element inside the dialog; from the first one, to the last |
  | `Escape` | Closes the dialog and returns focus to the trigger |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.SDK, only: [sdk_root: 1]

  @moja_ui_name "dialog"
  @default_size MojaUI.default(:size, "default")

  # Class strings of the shadcn/ui new-york v4 `dialog` registry item, in order.
  # Changed on purpose:
  # - The focus ring follows D7 (CONVENTIONS.md, "Focus"): `outline-none` on the
  #   content and `ring-offset-background focus:ring-2 focus:ring-ring
  #   focus:ring-offset-2 focus:outline-hidden` on the close button are gone.
  # - Logical direction: `left-[50%]` is `start-1/2` with the `rtl:` translate
  #   that undoes it, `right-4` is `end-4`, `sm:text-left` is `sm:text-start`.
  # - Radix's `data-[state=…]:animate-*` classes need tw-animate-css, which MojaUI
  #   does not ship. UI SDK marks the first and last frame with
  #   `data-starting-style` and `data-ending-style`, so the same fade and zoom
  #   are plain transitions on those attributes, off under reduced motion.
  # - The close button's `data-[state=open]:*` colours: UI SDK sets no state on a
  #   close part, so they are dropped.
  @overlay "fixed inset-0 z-50 bg-black/50 transition-opacity duration-200 " <>
             "data-starting-style:opacity-0 data-ending-style:opacity-0 " <>
             "motion-reduce:transition-none"

  @content "fixed top-1/2 start-1/2 z-50 grid w-full max-w-[calc(100%-2rem)] " <>
             "-translate-x-1/2 rtl:translate-x-1/2 -translate-y-1/2 gap-4 rounded-lg border " <>
             "bg-background p-6 shadow-lg duration-200 " <>
             "transition-[opacity,scale] data-starting-style:scale-95 data-starting-style:opacity-0 " <>
             "data-ending-style:scale-95 data-ending-style:opacity-0 " <>
             "motion-reduce:transition-none sm:max-w-lg"

  @close "absolute top-4 end-4 rounded-xs opacity-70 transition-opacity hover:opacity-100 " <>
           "disabled:pointer-events-none " <>
           "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4"

  ## Root

  attr :id, :string,
    required: true,
    doc: "The dialog's id. Every part takes it as `for` and derives its own id from it."

  attr :open, :boolean,
    default: false,
    doc: "Whether the dialog is open. The server owns it; changing it sends no event back."

  attr :on_open_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person opens or closes it: `%{"id" => id, "open" => boolean}`.|

  attr :target, :any, default: nil, doc: "`phx-target` for `on_open_change`."
  attr :class, :any, default: nil, doc: "Merged onto the wrapper, which is `display: contents`."
  attr :rest, :global
  slot :inner_block, required: true

  def dialog(assigns) do
    ~H"""
    <.sdk_root
      id={@id}
      strategy="attrs"
      open={@open}
      on_open_change={@on_open_change}
      target={@target}
      class={cn(["contents", @class])}
      {@rest}
    >
      <ui-dialog
        data-moja-el
        id={"#{@id}-dialog"}
        pending-announcement={dgettext("moja_ui", "Loading")}
        {MojaUI.SDK.part_attrs()}
      >
        {render_slot(@inner_block)}
      </ui-dialog>
    </.sdk_root>
    """
  end

  ## Trigger and close

  attr :for, :string, required: true, doc: "The `id` of the `dialog` this part belongs to."

  attr :variant, :string,
    default: "default",
    doc: "The button's variant, as on `button`: `default`, `outline`, `secondary`, `ghost`…"

  attr :size, :string, default: @default_size, doc: "The button's size, as on `button`."

  attr :label, :string,
    default: nil,
    doc: "The button's name for assistive technology. Required when it shows only an icon."

  attr :class, :any, default: nil, doc: "Merged onto the button."
  attr :rest, :global, doc: "Spread on the button."
  slot :inner_block, required: true, doc: "The button's content."

  def dialog_trigger(assigns) do
    if String.starts_with?(assigns.size, "icon") and is_nil(assigns.label) do
      raise ArgumentError,
            "dialog_trigger with size #{inspect(assigns.size)} shows only an icon, " <>
              "so it needs a `label` (its accessible name)"
    end

    assigns =
      assign(
        assigns,
        :classes,
        button_variants(variant: assigns.variant, size: assigns.size)
      )

    ~H"""
    <ui-dialog-trigger id={"#{@for}-trigger"} {MojaUI.SDK.part_attrs()}>
      <button
        type="button"
        id={"#{@for}-trigger-button"}
        class={cn([@classes, @class])}
        aria-label={@label}
        {MojaUI.SDK.part_attrs()}
        {@rest}
      >
        {render_slot(@inner_block)}
      </button>
    </ui-dialog-trigger>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `dialog` this part belongs to."

  attr :id, :string,
    default: nil,
    doc: ~s|Defaults to `"<for>-close"`. Give each further `dialog_close` in one dialog its own.|

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "One button (`<.button>` or `<button>`), which closes the dialog."

  def dialog_close(assigns) do
    ~H"""
    <ui-dialog-close id={@id || "#{@for}-close"} class={@class} {wrapper_attrs()} {@rest}>
      {render_slot(@inner_block)}
    </ui-dialog-close>
    """
  end

  ## Content

  attr :for, :string, required: true, doc: "The `id` of the `dialog` this part belongs to."
  attr :show_close, :boolean, default: true, doc: "Shows the close button in the corner."

  attr :close_label, :string,
    default: nil,
    doc: ~s|The close button's name for assistive technology. Defaults to the translated "Close".|

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dialog_content(assigns) do
    assigns = assign(assigns, overlay: @overlay, content: @content, close: @close)

    ~H"""
    <ui-dialog-backdrop
      hidden
      id={"#{@for}-backdrop"}
      class={@overlay}
      {MojaUI.SDK.part_attrs()}
    >
    </ui-dialog-backdrop>
    <ui-dialog-content
      hidden
      id={"#{@for}-content"}
      class={cn([@content, @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
      <ui-dialog-close :if={@show_close} id={"#{@for}-close-x"} {MojaUI.SDK.part_attrs()}>
        <button
          type="button"
          id={"#{@for}-close-x-button"}
          class={@close}
          {MojaUI.SDK.part_attrs()}
        >
          <.icon name="x" />
          <span class="sr-only">{@close_label || dgettext("moja_ui", "Close")}</span>
        </button>
      </ui-dialog-close>
    </ui-dialog-content>
    """
  end

  ## Layout and text

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dialog_header(assigns) do
    ~H"""
    <div class={cn(["flex flex-col gap-2 text-center sm:text-start", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dialog_footer(assigns) do
    ~H"""
    <div class={cn(["flex flex-col-reverse gap-2 sm:flex-row sm:justify-end", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `dialog` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dialog_title(assigns) do
    ~H"""
    <ui-dialog-title
      id={"#{@for}-title"}
      class={cn(["text-lg leading-none font-semibold", @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-dialog-title>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `dialog` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dialog_description(assigns) do
    ~H"""
    <ui-dialog-description
      id={"#{@for}-description"}
      class={cn(["text-sm text-muted-foreground", @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-dialog-description>
    """
  end

  # A close part binds the caller's button, its direct child, and UI SDK writes
  # ARIA and data attributes on that button too. The part's `phx-mounted`
  # protects both, since the caller's markup cannot carry it.
  defp wrapper_attrs do
    ignored = MojaUI.SDK.ignored_attributes()

    %{
      "phx-mounted" =>
        ignored
        |> JS.ignore_attributes()
        |> JS.ignore_attributes(ignored, to: {:inner, ":scope > button, :scope > a"})
    }
  end
end
