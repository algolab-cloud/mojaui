defmodule MojaUI.Components.Sheet do
  @moduledoc """
  A panel that slides over the page from one of its edges.

  Class C: UI SDK's drawer (`import "moja_ui/drawer"`) with a `side`, as
  `docs/decisions/M0-01-container-strategy.md` chose for the sheet. Strategy:
  attrs, so forms, streams and server updates inside it work while it is open.

      <.sheet id="filters" side="end" open={@filtering} on_open_change="filtering">
        <.sheet_trigger for="filters" variant="outline">Filters</.sheet_trigger>
        <.sheet_content for="filters">
          <.sheet_header>
            <.sheet_title for="filters">Filters</.sheet_title>
            <.sheet_description for="filters">Narrow the list.</.sheet_description>
          </.sheet_header>
          …
          <.sheet_footer>
            <.sheet_close for="filters"><.button variant="outline">Done</.button></.sheet_close>
          </.sheet_footer>
        </.sheet_content>
      </.sheet>

  `side` is `start`, `end` (the default), `top` or `bottom`. `start` and `end`
  follow the page's direction: in a right-to-left page `end` is the left edge.
  The sheet is square and flush with its edge, with a 1 px border on its inner
  edge only. A side sheet is `w-3/4`, at most `sm:max-w-sm`; a top or bottom
  sheet is as wide as the page and as tall as its content. To change the width,
  use `data-[side=right]:sm:max-w-md` and `data-[side=left]:sm:max-w-md`.

  Every part takes `for`, the `id` of its `sheet`, and derives its own id from
  it (`filters-content`, `filters-title`…), because UI SDK needs a stable
  server-rendered `id` on every part. The content sits in a viewport rendered
  on the server (`filters-viewport`); UI SDK would insert one of its own
  otherwise, and the next patch would pull the content out of it.

  `sheet_title` is required inside `sheet_content`: UI SDK points the
  content's `aria-labelledby` at it. `sheet_description` becomes
  `aria-describedby`.

  ## Opening and closing

  - The person opens it with the trigger, and closes it with Escape, a press on
    the overlay, a drag towards its edge, the close button or a `sheet_close`.
  - The server owns `open`. Changing it opens or closes the sheet without an
    event coming back. `MojaUI.JS.open("#filters")` and
    `MojaUI.JS.close("#filters")` do the same in the browser only.
  - When the person opens or closes it, `on_open_change` receives
    `%{"id" => "filters", "open" => false}`.

  ## Keyboard

  Pattern: Dialog (Modal)

  | Key | Action |
  |---|---|
  | `Tab` | Moves focus to the next focusable element inside the sheet; from the last one, to the first |
  | `Shift + Tab` | Moves focus to the previous focusable element inside the sheet; from the first one, to the last |
  | `Escape` | Closes the sheet and returns focus to the trigger |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.SDK, only: [sdk_root: 1]

  @moja_ui_name "sheet"
  @default_size MojaUI.default(:size, "default")

  # Class strings of the shadcn/ui new-york v4 `sheet` registry item, in order.
  # Changed on purpose:
  # - The side comes from UI SDK's `data-side` on the content, which is the
  #   physical edge (`start` and `end` resolved for the page's direction). So
  #   the inner-edge border is the physical `border-l` or `border-r` keyed on
  #   it, which is right in both directions; a logical `border-s` would be the
  #   wrong edge in a right-to-left page.
  # - UI SDK places and slides the sheet (the viewport and the content's
  #   `translate`), so `inset-*`, `right-0` and Radix's `slide-in-*` classes are
  #   gone; it fades instead of sliding under reduced motion.
  # - The viewport classes repeat what UI SDK sets on it once it runs, so a
  #   sheet open in the server's HTML is placed before then.
  # - D7 focus and logical direction on the close button, as in `dialog`.
  @overlay "fixed inset-0 z-50 bg-black/50"

  @viewport "fixed inset-0 z-50 flex flex-col justify-end pointer-events-none " <>
              "data-[side=top]:justify-start data-[side=left]:flex-row data-[side=right]:flex-row " <>
              "data-[side=right]:justify-end *:pointer-events-auto"

  @content "relative flex flex-col gap-4 bg-background shadow-lg " <>
             "data-[side=right]:h-full data-[side=right]:w-3/4 data-[side=right]:border-l " <>
             "data-[side=right]:sm:max-w-sm " <>
             "data-[side=left]:h-full data-[side=left]:w-3/4 data-[side=left]:border-r " <>
             "data-[side=left]:sm:max-w-sm " <>
             "data-[side=top]:h-auto data-[side=top]:w-full data-[side=top]:border-b " <>
             "data-[side=bottom]:h-auto data-[side=bottom]:w-full data-[side=bottom]:border-t"

  @close "absolute top-4 end-4 rounded-xs opacity-70 transition-opacity hover:opacity-100 " <>
           "disabled:pointer-events-none " <>
           "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4"

  ## Root

  attr :id, :string,
    required: true,
    doc: "The sheet's id. Every part takes it as `for` and derives its own id from it."

  attr :side, :string,
    default: "end",
    values: ~w(start end top bottom),
    doc: "The edge it slides from. `start` and `end` follow the page's direction."

  attr :open, :boolean,
    default: false,
    doc: "Whether the sheet is open. The server owns it; changing it sends no event back."

  attr :on_open_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person opens or closes it: `%{"id" => id, "open" => boolean}`.|

  attr :target, :any, default: nil, doc: "`phx-target` for `on_open_change`."
  attr :class, :any, default: nil, doc: "Merged onto the wrapper, which is `display: contents`."
  attr :rest, :global
  slot :inner_block, required: true

  def sheet(assigns) do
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
        id={"#{@id}-sheet"}
        side={@side}
        pending-announcement={dgettext("moja_ui", "Loading")}
        {MojaUI.SDK.part_attrs()}
      >
        {render_slot(@inner_block)}
      </ui-drawer>
    </.sdk_root>
    """
  end

  ## Trigger and close

  attr :for, :string, required: true, doc: "The `id` of the `sheet` this part belongs to."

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
  def sheet_trigger(assigns) do
    if String.starts_with?(assigns.size, "icon") and is_nil(assigns.label) do
      raise ArgumentError,
            "sheet_trigger with size #{inspect(assigns.size)} shows only an icon, " <>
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

  attr :for, :string, required: true, doc: "The `id` of the `sheet` this part belongs to."

  attr :id, :string,
    default: nil,
    doc: ~s|Defaults to `"<for>-close"`. Give each further `sheet_close` in one sheet its own.|

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "One button (`<.button>` or `<button>`), which closes the sheet."

  def sheet_close(assigns) do
    ~H"""
    <ui-drawer-close id={@id || "#{@for}-close"} class={@class} {wrapper_attrs()} {@rest}>
      {render_slot(@inner_block)}
    </ui-drawer-close>
    """
  end

  ## Content

  attr :for, :string, required: true, doc: "The `id` of the `sheet` this part belongs to."
  attr :show_close, :boolean, default: true, doc: "Shows the close button in the corner."

  attr :close_label, :string,
    default: nil,
    doc: ~s|The close button's name for assistive technology. Defaults to the translated "Close".|

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def sheet_content(assigns) do
    assigns =
      assign(assigns, overlay: @overlay, viewport: @viewport, content: @content, close: @close)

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

  def sheet_header(assigns) do
    ~H"""
    <div class={cn(["flex flex-col gap-1.5 p-4", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def sheet_footer(assigns) do
    ~H"""
    <div class={cn(["mt-auto flex flex-col gap-2 p-4", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `sheet` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def sheet_title(assigns) do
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

  attr :for, :string, required: true, doc: "The `id` of the `sheet` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def sheet_description(assigns) do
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
