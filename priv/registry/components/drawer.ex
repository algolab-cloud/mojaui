defmodule MojaUI.Components.Drawer do
  @moduledoc """
  A sheet that rises from the bottom of the screen and can be dragged away.

  Class C: UI SDK's drawer (`import "moja_ui/drawer"`). Strategy: attrs, so
  forms, streams and server updates inside it work while it is open
  (`docs/decisions/M0-01-container-strategy.md`).

      <.drawer id="goal" open={@editing} on_open_change="editing">
        <.drawer_trigger for="goal" variant="outline">Set a goal</.drawer_trigger>
        <.drawer_content for="goal">
          <.drawer_header>
            <.drawer_title for="goal">Move goal</.drawer_title>
            <.drawer_description for="goal">Set your daily goal.</.drawer_description>
          </.drawer_header>
          …
          <.drawer_footer>
            <.button phx-click="save">Submit</.button>
            <.drawer_close for="goal"><.button variant="outline">Cancel</.button></.drawer_close>
          </.drawer_footer>
        </.drawer_content>
      </.drawer>

  The drawer is the bottom sheet of shadcn's drawer: as wide as the page,
  rounded at the top (`rounded-t-lg`), at most 80% of the screen tall, with a
  handle bar at the top. The bar only shows that the sheet can be dragged; it
  is not a control. For a panel from another edge use `sheet`.

  Every part takes `for`, the `id` of its `drawer`, and derives its own id from
  it (`goal-content`, `goal-title`…), because UI SDK needs a stable
  server-rendered `id` on every part. The content sits in a viewport rendered
  on the server (`goal-viewport`); UI SDK would insert one of its own
  otherwise, and the next patch would pull the content out of it.

  `drawer_title` is required inside `drawer_content`: UI SDK points the
  content's `aria-labelledby` at it. `drawer_description` becomes
  `aria-describedby`.

  ## Opening and closing

  - The person opens it with the trigger, and closes it with Escape, a press on
    the overlay, a drag downwards or a `drawer_close`.
  - The server owns `open`. Changing it opens or closes the drawer without an
    event coming back. `MojaUI.JS.open("#goal")` and `MojaUI.JS.close("#goal")`
    do the same in the browser only.
  - When the person opens or closes it, `on_open_change` receives
    `%{"id" => "goal", "open" => false}`.

  ## Keyboard

  Pattern: Dialog (Modal)

  | Key | Action |
  |---|---|
  | `Tab` | Moves focus to the next focusable element inside the drawer; from the last one, to the first |
  | `Shift + Tab` | Moves focus to the previous focusable element inside the drawer; from the first one, to the last |
  | `Escape` | Closes the drawer and returns focus to the trigger |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.SDK, only: [sdk_root: 1]

  @moja_ui_name "drawer"
  @default_size MojaUI.default(:size, "default")

  # Class strings of the shadcn/ui new-york v4 `drawer` registry item (its
  # `bottom` direction), in order. Changed on purpose:
  # - UI SDK places and slides the sheet (the viewport and the content's
  #   `translate`), so `fixed inset-x-0 bottom-0` is gone; it fades instead of
  #   sliding under reduced motion.
  # - The viewport classes repeat what UI SDK sets on it once it runs.
  # - `md:text-left` is `md:text-start`.
  # - The optional close button in the corner is `dialog`'s, with D7 focus.
  @overlay "fixed inset-0 z-50 bg-black/50"

  @viewport "fixed inset-0 z-50 flex flex-col justify-end pointer-events-none " <>
              "*:pointer-events-auto"

  @content "group/drawer-content relative flex h-auto w-full flex-col bg-background " <>
             "mt-24 max-h-[80vh] rounded-t-lg border-t"

  @handle "mx-auto mt-4 h-2 w-[100px] shrink-0 rounded-full bg-muted"

  @close "absolute top-4 end-4 rounded-xs opacity-70 transition-opacity hover:opacity-100 " <>
           "disabled:pointer-events-none " <>
           "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4"

  ## Root

  attr :id, :string,
    required: true,
    doc: "The drawer's id. Every part takes it as `for` and derives its own id from it."

  attr :open, :boolean,
    default: false,
    doc: "Whether the drawer is open. The server owns it; changing it sends no event back."

  attr :on_open_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person opens or closes it: `%{"id" => id, "open" => boolean}`.|

  attr :target, :any, default: nil, doc: "`phx-target` for `on_open_change`."
  attr :class, :any, default: nil, doc: "Merged onto the wrapper, which is `display: contents`."
  attr :rest, :global
  slot :inner_block, required: true

  def drawer(assigns) do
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
      <ui-drawer
        data-moja-el
        id={"#{@id}-drawer"}
        side="bottom"
        pending-announcement={dgettext("moja_ui", "Loading")}
        {MojaUI.SDK.part_attrs()}
      >
        {render_slot(@inner_block)}
      </ui-drawer>
    </.sdk_root>
    """
  end

  ## Trigger and close

  attr :for, :string, required: true, doc: "The `id` of the `drawer` this part belongs to."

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

  # The trigger renders its own button so that it has a server-rendered id
  # (see `dialog_trigger`): focus returns to it after a patch.
  def drawer_trigger(assigns) do
    if String.starts_with?(assigns.size, "icon") and is_nil(assigns.label) do
      raise ArgumentError,
            "drawer_trigger with size #{inspect(assigns.size)} shows only an icon, " <>
              "so it needs a `label` (its accessible name)"
    end

    assigns =
      assign(assigns, :classes, button_variants(variant: assigns.variant, size: assigns.size))

    ~H"""
    <ui-drawer-trigger id={"#{@for}-trigger"} {MojaUI.SDK.part_attrs()}>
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
    </ui-drawer-trigger>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `drawer` this part belongs to."

  attr :id, :string,
    default: nil,
    doc: ~s|Defaults to `"<for>-close"`. Give each further `drawer_close` in one drawer its own.|

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "One button (`<.button>` or `<button>`), which closes the drawer."

  def drawer_close(assigns) do
    ~H"""
    <ui-drawer-close id={@id || "#{@for}-close"} class={@class} {wrapper_attrs()} {@rest}>
      {render_slot(@inner_block)}
    </ui-drawer-close>
    """
  end

  ## Content

  attr :for, :string, required: true, doc: "The `id` of the `drawer` this part belongs to."

  attr :show_close, :boolean,
    default: false,
    doc: "Shows a close button in the corner. shadcn's drawer has none; a `drawer_close` does it."

  attr :close_label, :string,
    default: nil,
    doc: ~s|The close button's name for assistive technology. Defaults to the translated "Close".|

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def drawer_content(assigns) do
    assigns =
      assign(assigns,
        overlay: @overlay,
        viewport: @viewport,
        content: @content,
        handle: @handle,
        close: @close
      )

    ~H"""
    <ui-drawer-backdrop
      hidden
      id={"#{@for}-backdrop"}
      class={@overlay}
      {MojaUI.SDK.part_attrs()}
    >
    </ui-drawer-backdrop>
    <ui-drawer-viewport id={"#{@for}-viewport"} class={@viewport} {MojaUI.SDK.part_attrs()}>
      <ui-drawer-content
        hidden
        id={"#{@for}-content"}
        class={cn([@content, @class])}
        {MojaUI.SDK.part_attrs()}
        {@rest}
      >
        <div id={"#{@for}-handle"} aria-hidden="true" class={@handle}></div>
        {render_slot(@inner_block)}
        <ui-drawer-close :if={@show_close} id={"#{@for}-close-x"} {MojaUI.SDK.part_attrs()}>
          <button
            type="button"
            id={"#{@for}-close-x-button"}
            class={@close}
            {MojaUI.SDK.part_attrs()}
          >
            <.icon name="x" />
            <span class="sr-only">{@close_label || dgettext("moja_ui", "Close")}</span>
          </button>
        </ui-drawer-close>
      </ui-drawer-content>
    </ui-drawer-viewport>
    """
  end

  ## Layout and text

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def drawer_header(assigns) do
    ~H"""
    <div
      class={cn(["flex flex-col gap-0.5 p-4 text-center md:gap-1.5 md:text-start", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def drawer_footer(assigns) do
    ~H"""
    <div class={cn(["mt-auto flex flex-col gap-2 p-4", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `drawer` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def drawer_title(assigns) do
    ~H"""
    <ui-drawer-title
      id={"#{@for}-title"}
      class={cn(["font-semibold text-foreground", @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-drawer-title>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `drawer` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def drawer_description(assigns) do
    ~H"""
    <ui-drawer-description
      id={"#{@for}-description"}
      class={cn(["text-sm text-muted-foreground", @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-drawer-description>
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
