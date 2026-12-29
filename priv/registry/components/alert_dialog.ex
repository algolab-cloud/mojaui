defmodule MojaUI.Components.AlertDialog do
  @moduledoc """
  A question over the page that must be answered before the person goes on.

  Built on UI SDK's alert dialog (`import "moja_ui/alert_dialog"`). Its content
  stays live, as in `dialog`. Unlike a dialog it has the `alertdialog` role, a
  press outside never closes it, and it opens with focus on the cancel button,
  the least destructive answer.

      <.alert_dialog id="delete-account" open={@confirming} on_open_change="confirming">
        <.alert_dialog_trigger for="delete-account" variant="destructive">
          Delete account
        </.alert_dialog_trigger>
        <.alert_dialog_content for="delete-account">
          <.alert_dialog_header>
            <.alert_dialog_title for="delete-account">Delete your account?</.alert_dialog_title>
            <.alert_dialog_description for="delete-account">
              This cannot be undone.
            </.alert_dialog_description>
          </.alert_dialog_header>
          <.alert_dialog_footer>
            <.alert_dialog_cancel for="delete-account">
              <.button variant="outline">Cancel</.button>
            </.alert_dialog_cancel>
            <.alert_dialog_action for="delete-account">
              <.button variant="destructive" phx-click="delete">Delete</.button>
            </.alert_dialog_action>
          </.alert_dialog_footer>
        </.alert_dialog_content>
      </.alert_dialog>

  Every part takes `for`, the `id` of its `alert_dialog`, and derives its own
  id from it (`delete-account-content`, `delete-account-title`…), because UI
  SDK needs a stable server-rendered `id` on every part.

  `alert_dialog_cancel` and `alert_dialog_action` wrap the caller's button, as
  shadcn's `asChild` does. Both close the dialog. The action's button keeps its
  own `phx-click`, so the action is an ordinary LiveView event; the close that
  follows reaches `on_open_change` as `open: false`. Focus starts on the
  cancel button wherever it is in the footer.

  `alert_dialog_title` is required inside `alert_dialog_content`: UI SDK points
  the content's `aria-labelledby` at it. `alert_dialog_description` becomes
  `aria-describedby`; give one, since the question needs its consequence.

  ## Opening and closing

  - The person opens it with the trigger, and closes it with Escape, the cancel
    button or the action button. A press outside does nothing.
  - The server owns `open`. Changing it opens or closes the dialog without an
    event coming back. `MojaUI.JS.open("#delete-account")` and
    `MojaUI.JS.close("#delete-account")` do the same in the browser only.
  - When the person opens or closes it, `on_open_change` receives
    `%{"id" => "delete-account", "open" => false}`.

  ## Keyboard

  Pattern: Alert Dialog

  | Key | Action |
  |---|---|
  | `Tab` | Moves focus to the next focusable element inside the dialog; from the last one, to the first |
  | `Shift + Tab` | Moves focus to the previous focusable element inside the dialog; from the first one, to the last |
  | `Escape` | Closes the dialog and returns focus to the trigger |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.SDK, only: [sdk_root: 1]

  @moja_ui_name "alert_dialog"
  @default_size MojaUI.default(:size, "default")

  # Class strings of the shadcn/ui new-york v4 `alert-dialog` registry item, in
  # order. Changed on purpose, as in `dialog`:
  # - D7 focus: no `outline-none` on the content.
  # - Logical direction: `left-[50%]` is `start-1/2` with the `rtl:` translate
  #   that undoes it; `sm:…:text-left` is `sm:…:text-start`.
  # - Radix's `data-[state=…]:animate-*` need tw-animate-css, which mojaui does
  #   not ship: the same fade and zoom are transitions on UI SDK's
  #   `data-starting-style` and `data-ending-style`, off under reduced motion.
  # - `alert-dialog-media` (an icon above the title) is not a part here.
  @overlay "fixed inset-0 z-50 bg-black/50 transition-opacity duration-(--motion-base) ease-enter " <>
             "data-starting-style:opacity-0 data-ending-style:opacity-0 " <>
             "motion-reduce:transition-none"

  @content "group/alert-dialog-content fixed top-1/2 start-1/2 z-50 grid w-full " <>
             "max-w-[calc(100%-2rem)] -translate-x-1/2 rtl:translate-x-1/2 -translate-y-1/2 " <>
             "gap-4 rounded-lg border bg-background p-6 shadow-lg duration-(--motion-base) ease-enter " <>
             "data-[size=sm]:max-w-xs " <>
             "transition-[opacity,scale] data-starting-style:scale-95 data-starting-style:opacity-0 " <>
             "data-ending-style:scale-95 data-ending-style:opacity-0 " <>
             "motion-reduce:transition-none data-[size=default]:sm:max-w-lg"

  @header "grid grid-rows-[auto_1fr] place-items-center gap-1.5 text-center " <>
            "sm:group-data-[size=default]/alert-dialog-content:place-items-start " <>
            "sm:group-data-[size=default]/alert-dialog-content:text-start"

  @footer "flex flex-col-reverse gap-2 " <>
            "group-data-[size=sm]/alert-dialog-content:grid " <>
            "group-data-[size=sm]/alert-dialog-content:grid-cols-2 sm:flex-row sm:justify-end"

  ## Root

  attr :id, :string,
    required: true,
    doc: "The alert dialog's id. Every part takes it as `for` and derives its own id from it."

  attr :open, :boolean,
    default: false,
    doc: "Whether it is open. The server owns it; changing it sends no event back."

  attr :on_open_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person opens or closes it: `%{"id" => id, "open" => boolean}`.|

  attr :target, :any, default: nil, doc: "`phx-target` for `on_open_change`."
  attr :class, :any, default: nil, doc: "Merged onto the wrapper, which is `display: contents`."
  attr :rest, :global
  slot :inner_block, required: true

  def alert_dialog(assigns) do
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
      <ui-alert-dialog
        data-moja-el
        id={"#{@id}-dialog"}
        pending-announcement={dgettext("moja_ui", "Loading")}
        {MojaUI.SDK.part_attrs()}
      >
        {render_slot(@inner_block)}
      </ui-alert-dialog>
    </.sdk_root>
    """
  end

  ## Trigger

  attr :for, :string, required: true, doc: "The `id` of the `alert_dialog` this part belongs to."

  attr :variant, :string,
    default: "default",
    doc: "The button's variant, as on `button`: `default`, `destructive`, `outline`…"

  attr :size, :string, default: @default_size, doc: "The button's size, as on `button`."

  attr :label, :string,
    default: nil,
    doc: "The button's name for assistive technology. Required when it shows only an icon."

  attr :class, :any, default: nil, doc: "Merged onto the button."
  attr :rest, :global, doc: "Spread on the button."
  slot :inner_block, required: true, doc: "The button's content."

  # The trigger renders its own button so that it has a server-rendered id
  # (see `dialog_trigger`): focus returns to it after a patch.
  def alert_dialog_trigger(assigns) do
    if String.starts_with?(assigns.size, "icon") and is_nil(assigns.label) do
      raise ArgumentError,
            "alert_dialog_trigger with size #{inspect(assigns.size)} shows only an icon, " <>
              "so it needs a `label` (its accessible name)"
    end

    assigns =
      assign(assigns, :classes, button_variants(variant: assigns.variant, size: assigns.size))

    ~H"""
    <ui-alert-dialog-trigger id={"#{@for}-trigger"} {MojaUI.SDK.part_attrs()}>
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
    </ui-alert-dialog-trigger>
    """
  end

  ## Content

  attr :for, :string, required: true, doc: "The `id` of the `alert_dialog` this part belongs to."

  attr :size, :string,
    default: "default",
    values: ~w(default sm),
    doc: "`sm` is a narrow dialog whose two buttons share the footer's width."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def alert_dialog_content(assigns) do
    assigns = assign(assigns, overlay: @overlay, content: @content)

    ~H"""
    <ui-alert-dialog-backdrop
      hidden
      id={"#{@for}-backdrop"}
      class={@overlay}
      {MojaUI.SDK.part_attrs()}
    >
    </ui-alert-dialog-backdrop>
    <ui-alert-dialog-content
      hidden
      id={"#{@for}-content"}
      data-size={@size}
      initial-focus={"##{@for}-cancel > button"}
      class={cn([@content, @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-alert-dialog-content>
    """
  end

  ## Answers

  attr :for, :string, required: true, doc: "The `id` of the `alert_dialog` this part belongs to."

  attr :id, :string,
    default: nil,
    doc: ~s|Defaults to `"<for>-cancel"`. Focus starts on the button inside it.|

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: ~s|One button (`<.button variant="outline">` or `<button>`), which closes the dialog.|

  def alert_dialog_cancel(assigns) do
    ~H"""
    <ui-alert-dialog-close
      id={@id || "#{@for}-cancel"}
      value="cancel"
      class={@class}
      {wrapper_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-alert-dialog-close>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `alert_dialog` this part belongs to."

  attr :id, :string,
    default: nil,
    doc: ~s|Defaults to `"<for>-action"`. Give each further action in one dialog its own.|

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc:
      "One button, which closes the dialog. Its own `phx-click` (or a `type=\"submit\"` " <>
        "with `form`) does the work."

  def alert_dialog_action(assigns) do
    ~H"""
    <ui-alert-dialog-close
      id={@id || "#{@for}-action"}
      value="confirm"
      class={@class}
      {wrapper_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-alert-dialog-close>
    """
  end

  ## Layout and text

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def alert_dialog_header(assigns) do
    assigns = assign(assigns, :header, @header)

    ~H"""
    <div class={cn([@header, @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def alert_dialog_footer(assigns) do
    assigns = assign(assigns, :footer, @footer)

    ~H"""
    <div class={cn([@footer, @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `alert_dialog` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def alert_dialog_title(assigns) do
    ~H"""
    <ui-alert-dialog-title
      id={"#{@for}-title"}
      class={cn(["text-lg font-semibold", @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-alert-dialog-title>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `alert_dialog` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def alert_dialog_description(assigns) do
    ~H"""
    <ui-alert-dialog-description
      id={"#{@for}-description"}
      class={cn(["text-sm text-muted-foreground", @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-alert-dialog-description>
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
