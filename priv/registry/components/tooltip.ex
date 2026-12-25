defmodule MojaUI.Components.Tooltip do
  @moduledoc """
  A short hint that names or describes a control, shown on hover and on keyboard focus.

  Class C: UI SDK's `ui-tooltip`, strategy `ignore`. Shapes and classes are
  shadcn/ui new-york v4's: a `bg-foreground` bubble with a small arrow.

      <.tooltip id="save-tip">
        <.tooltip_trigger>
          <button type="button">Save</button>
        </.tooltip_trigger>
        <.tooltip_content>Save your changes</.tooltip_content>
      </.tooltip>

  `tooltip_trigger` wraps the caller's own button or link, which stays what it
  is. The content is in the page from the start, hidden, and the trigger's
  `aria-describedby` points at it, so a screen reader hears the hint with the
  control. A trigger with no name of its own (an icon-only button) is named by
  the tooltip instead (`aria-labelledby`); pass `type="label"` to name a
  trigger that has an `aria-label` too, so the same words are not read twice.

  It shows on hover (after `delay`, 0 ms as shadcn's provider), and at once on
  keyboard focus. It stays while the pointer moves from the trigger onto the
  bubble, and `Escape` hides it without moving focus (WCAG 1.4.13: dismissible,
  hoverable, persistent).

  The wrapper is `phx-update="ignore"`, so a patch never strips what UI SDK
  wrote. When the server changes the text inside, the wrapper's id carries a
  short hash of the content, so LiveView mounts the widget again with the new
  text. The element itself keeps `id={@id}`, so `MojaUI.JS.open("#save-tip")`
  and tests use the id you wrote.

  A tooltip cannot be focused and shows nothing on a touch screen (a tap only
  presses the trigger). Never put the only copy of information a touch user
  needs in a tooltip: it takes plain text, no links or buttons. Use a popover
  for anything interactive.

  ## Keyboard

  Pattern: Tooltip

  | Key | Action |
  |---|---|
  | `Escape` | Hides the tooltip. Focus stays on the trigger |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  import MojaUI.SDK, only: [sdk_root: 1]

  @moja_ui_name "tooltip"

  # The arrow is a 10 px square (`size-2.5`) turned 45 degrees. Radix adds its
  # measured height to `sideOffset`, so the bubble sits `side_offset + 10` px
  # from the trigger; UI SDK's `side-offset` is the whole gap, so the same
  # number is added here and the gap matches shadcn's.
  @arrow_size 10

  attr :id, :string,
    required: true,
    doc: "The tooltip's id. The element keeps it; the wrapper adds a hash."

  attr :delay, :integer,
    default: 0,
    doc:
      "Milliseconds the pointer rests on the trigger before the tooltip shows (shadcn's provider default is 0). Keyboard focus shows it at once."

  attr :type, :string,
    default: nil,
    values: [nil, "label", "description"],
    doc:
      "`\"label\"` makes the content the trigger's name (`aria-labelledby`), `\"description\"` its description (`aria-describedby`). " <>
        "Leave it `nil` and UI SDK decides: a trigger with no name of its own is named, any other is described."

  attr :class, :any, default: nil, doc: "Merged after `inline-flex` on the wrapper."
  attr :rest, :global, doc: "Spread on the wrapper."
  slot :inner_block, required: true, doc: "`tooltip_trigger` and `tooltip_content`."

  def tooltip(assigns) do
    ~H"""
    <% inner = render_slot(@inner_block) %>
    <.sdk_root
      id={@id}
      remount={content_key(inner)}
      strategy="ignore"
      class={cn(["inline-flex", @class])}
      {@rest}
    >
      <ui-tooltip data-moja-el id={@id} delay={@delay} type={@type}>
        {inner}
      </ui-tooltip>
    </.sdk_root>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "The caller's own button or link, which stays that element."

  def tooltip_trigger(assigns) do
    ~H"""
    <ui-tooltip-trigger class={@class} {@rest}>{render_slot(@inner_block)}</ui-tooltip-trigger>
    """
  end

  attr :side, :string,
    default: "top",
    values: ~w(top right bottom left),
    doc:
      "Where the bubble opens. It flips to the other side when there is no room, and the arrow follows."

  attr :align, :string,
    default: "center",
    values: ~w(start center end),
    doc: "How it lines up along that edge. `start` and `end` follow the page's direction."

  attr :align_offset, :integer, default: 0, doc: "Moves it along that edge, in px."

  attr :side_offset, :integer,
    default: 0,
    doc: "Pixels between the arrow's tip and the trigger, as shadcn's `sideOffset`."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "Plain text."

  def tooltip_content(assigns) do
    assigns = assign(assigns, :gap, assigns.side_offset + @arrow_size)

    ~H"""
    <ui-tooltip-content
      hidden
      side={@side}
      align={@align}
      align-offset={@align_offset}
      side-offset={@gap}
      class={
        cn([
          "z-50 m-0 w-fit origin-(--transform-origin) rounded-md border-0 bg-foreground px-3 py-1.5 text-xs text-balance text-background",
          "overflow-visible transition-[opacity,scale] duration-150 ease-out",
          "data-starting-style:scale-95 data-starting-style:opacity-0",
          "data-ending-style:scale-95 data-ending-style:opacity-0",
          "data-instant:transition-none motion-reduce:transition-none",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
      <ui-tooltip-arrow class={
        cn([
          "z-50 size-2.5 rotate-45 rounded-xs bg-foreground fill-foreground",
          # UI SDK writes `position`, and `left` or `top` along the edge; these
          # classes put the arrow on the edge that faces the trigger. `data-side`
          # is where the bubble landed, in physical terms, so the horizontal
          # sides use physical `left-full` and `right-full` on purpose.
          "data-[side=top]:top-full data-[side=top]:-translate-y-[calc(50%+2px)]",
          "data-[side=bottom]:bottom-full data-[side=bottom]:translate-y-[calc(50%+2px)]",
          "data-[side=left]:left-full data-[side=left]:-translate-x-[calc(50%+2px)]",
          "data-[side=right]:right-full data-[side=right]:translate-x-[calc(50%+2px)]"
        ])
      } />
    </ui-tooltip-content>
    """
  end

  # The rendered content, as sdk_root's `remount` term: a change of text gives
  # the wrapper a new DOM id, so LiveView mounts the widget again (UI SDK's
  # elements are not patched, strategy `ignore`).
  defp content_key(inner) do
    inner
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
  end
end
