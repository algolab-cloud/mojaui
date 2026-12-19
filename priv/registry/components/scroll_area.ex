defmodule MojaUI.Components.ScrollArea do
  @moduledoc """
  A region that scrolls its content, with a thin scrollbar in the theme's colours.

  Class A: markup only, no JavaScript, and no scrollbar of its own. It is a plain
  element with `overflow: auto` and the standard `scrollbar-width` and
  `scrollbar-color` properties, so the browser's own scrolling (wheel, touch,
  keys, scroll anchoring) is kept. It differs from shadcn's, which draws its own
  scrollbar with Radix.

      <.scroll_area class="h-72 w-48 rounded-md border" label="Tags">
        <div class="p-4">…</div>
      </.scroll_area>

  Give the region a size (`h-72`, `max-h-96`, `w-96`); it scrolls when its
  content is larger. `orientation` picks the axis: `vertical` (the default),
  `horizontal` or `both`.

  The region is focusable (`tabindex="0"`) and named (`role="region"` with an
  `aria-label`), so a person who uses a keyboard can scroll it with the arrow
  keys (and a vertical one with `Page Up`, `Page Down`, `Home` and `End`), and a screen reader says what
  it is. `label` defaults to the translated "Scrollable region"; pass a more
  specific name when the page has several.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Tab` | Moves focus into the region and out of it |
  | `ArrowUp`, `ArrowDown`, `ArrowLeft`, `ArrowRight` | Scrolls the focused region a little along an axis it scrolls |
  | `PageUp`, `PageDown`, `Space`, `Home`, `End` | Scrolls a vertical region by a page, or to the start or the end |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "scroll_area"

  # `scrollbar-width: thin` and `scrollbar-color` are the standard properties
  # (Chrome 121, Safari 18.2, Firefox 64). The thumb is `--border`; the track is
  # transparent.
  @base "relative [scrollbar-width:thin] [scrollbar-color:var(--border)_transparent]"

  @styles [
    base: @base,
    variants: [
      orientation: %{
        "vertical" => "overflow-x-hidden overflow-y-auto",
        "horizontal" => "overflow-x-auto overflow-y-hidden",
        "both" => "overflow-auto"
      }
    ],
    defaults: [orientation: "vertical"]
  ]

  attr :orientation, :string,
    default: "vertical",
    values: ~w(vertical horizontal both),
    doc: "The axis that scrolls."

  attr :label, :string,
    default: nil,
    doc:
      "The region's accessible name (`aria-label`). Defaults to the translated " <>
        "\"Scrollable region\"."

  attr :class, :any, default: nil, doc: "Give the region a size here."
  attr :rest, :global
  slot :inner_block, required: true

  def scroll_area(assigns) do
    assigns = assign(assigns, :classes, cn([variants(@styles, assigns), assigns.class]))

    ~H"""
    <div
      role="region"
      tabindex="0"
      aria-label={@label || dgettext("moja_ui", "Scrollable region")}
      data-slot="scroll-area"
      data-orientation={@orientation}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end
end
