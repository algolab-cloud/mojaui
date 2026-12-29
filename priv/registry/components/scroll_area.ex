defmodule MojaUI.Components.ScrollArea do
  @moduledoc """
  A region that scrolls its content, with a thin scrollbar in the theme's colours.

  Markup only, no JavaScript, and no scrollbar of its own. It is a plain element
  with `overflow: auto` and the standard `scrollbar-width` and `scrollbar-color`
  properties, so the browser's own scrolling (wheel, touch, keys, scroll
  anchoring) is kept. It differs from shadcn's, which draws its own scrollbar
  with Radix.

      <.scroll_area class="h-72 w-48 rounded-md border" label="Tags">
        <div class="p-4">…</div>
      </.scroll_area>

  Give the region a size (`h-72`, `max-h-96`, `w-96`); it scrolls when its
  content is larger. `orientation` picks the axis: `vertical` (the default),
  `horizontal` or `both`.

  `edges="shadow"` draws a soft shade on an edge while there is more to see past
  it, and takes it away at the end. It is CSS only. It lies on the colour of the page;
  on another surface name that one: `class="[--scroll-surface:var(--card)]"`. An
  opaque child covers it, so it is for text and rows, not for a wall of pictures.

  `scrollbar="none"` hides the bar, and the region still scrolls in every way. Use it
  with `edges="shadow"`, so that something says there is more. `auto` is the
  browser's own bar.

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

  # The shade lies still on each edge; over it a patch in the surface's colour
  # scrolls with the content (`local`) and covers the shade at that end.
  @shade_vars "[--scroll-cover:var(--scroll-surface,var(--background))] " <>
                "[--scroll-shade:color-mix(in_oklab,var(--foreground)_12%,transparent)] bg-no-repeat "
  @shades %{
    "vertical" =>
      @shade_vars <>
        "[background-image:linear-gradient(var(--scroll-cover)_30%,transparent),linear-gradient(transparent,var(--scroll-cover)_70%),linear-gradient(var(--scroll-shade),transparent),linear-gradient(transparent,var(--scroll-shade))] " <>
        "[background-position:top,bottom,top,bottom] " <>
        "[background-size:100%_2rem,100%_2rem,100%_0.625rem,100%_0.625rem] " <>
        "[background-attachment:local,local,scroll,scroll]",
    "horizontal" =>
      @shade_vars <>
        "[background-image:linear-gradient(to_right,var(--scroll-cover)_30%,transparent),linear-gradient(to_left,var(--scroll-cover)_30%,transparent),linear-gradient(to_right,var(--scroll-shade),transparent),linear-gradient(to_left,var(--scroll-shade),transparent)] " <>
        "[background-position:left,right,left,right] " <>
        "[background-size:2rem_100%,2rem_100%,0.625rem_100%,0.625rem_100%] " <>
        "[background-attachment:local,local,scroll,scroll]",
    "both" =>
      @shade_vars <>
        "[background-image:linear-gradient(var(--scroll-cover)_30%,transparent),linear-gradient(transparent,var(--scroll-cover)_70%),linear-gradient(to_right,var(--scroll-cover)_30%,transparent),linear-gradient(to_left,var(--scroll-cover)_30%,transparent),linear-gradient(var(--scroll-shade),transparent),linear-gradient(transparent,var(--scroll-shade)),linear-gradient(to_right,var(--scroll-shade),transparent),linear-gradient(to_left,var(--scroll-shade),transparent)] " <>
        "[background-position:top,bottom,left,right,top,bottom,left,right] " <>
        "[background-size:100%_2rem,100%_2rem,2rem_100%,2rem_100%,100%_0.625rem,100%_0.625rem,0.625rem_100%,0.625rem_100%] " <>
        "[background-attachment:local,local,local,local,scroll,scroll,scroll,scroll]"
  }

  # `scrollbar-width: thin` and `scrollbar-color` are the standard properties
  # (Chrome 121, Safari 18.2, Firefox 64). The thumb is `--border`; the track is
  # transparent.
  @styles [
    base: "relative",
    variants: [
      scrollbar: %{
        "thin" => "[scrollbar-width:thin] [scrollbar-color:var(--border)_transparent]",
        "none" => "[scrollbar-width:none] [&::-webkit-scrollbar]:hidden",
        "auto" => ""
      },
      orientation: %{
        "vertical" => "overflow-x-hidden overflow-y-auto",
        "horizontal" => "overflow-x-auto overflow-y-hidden",
        "both" => "overflow-auto"
      }
    ],
    defaults: [orientation: "vertical", scrollbar: "thin"]
  ]

  attr :orientation, :string,
    default: "vertical",
    values: ~w(vertical horizontal both),
    doc: "The axis that scrolls."

  attr :edges, :string,
    default: "none",
    values: ~w(none shadow),
    doc: "`shadow`: a soft shade on an edge while there is more to see past it."

  attr :scrollbar, :string,
    default: "thin",
    values: ~w(thin none auto),
    doc: "`none` hides the bar, and the region still scrolls. `auto` is the browser's own."

  attr :label, :string,
    default: nil,
    doc:
      "The region's accessible name (`aria-label`). Defaults to the translated " <>
        "\"Scrollable region\"."

  attr :class, :any, default: nil, doc: "Give the region a size here."
  attr :rest, :global
  slot :inner_block, required: true

  def scroll_area(assigns) do
    shade = if assigns.edges == "shadow", do: @shades[assigns.orientation]
    assigns = assign(assigns, :classes, cn([variants(@styles, assigns), shade, assigns.class]))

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
