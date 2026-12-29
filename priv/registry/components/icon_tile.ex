defmodule MojaUI.Components.IconTile do
  @moduledoc """
  A small square that gives an icon the same size and surface everywhere.

  Markup only, no JavaScript. For the start of a list row, the top of a card, a
  figure or an empty state:

      <.icon_tile><.icon name="bell" /></.icon_tile>
      <.icon_tile variant="soft" tone="success"><.icon name="check" /></.icon_tile>
      <.icon_tile variant="solid" size="lg"><.icon name="package" /></.icon_tile>

  The tile sizes the icon, so the icon needs no class of its own. `tone` colours
  it with a token of your theme. A `solid` tile is filled, and warning and info are
  colours for text and dots only, so those two raise an `ArgumentError` there.

  `hover="grow"` or `hover="tilt"` moves the tile or its icon under the pointer. A tile in
  a card, an item, a link or a button follows that one, also with the keyboard:

      <.item navigate="/inbox">
        <.icon_tile hover="tilt"><.icon name="bell" /></.icon_tile>…
      </.item>

  The tile says nothing to a screen reader: put the meaning in the text beside it.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "icon_tile"

  # Adapted from ReUI's Icon Tile (MIT, see THIRD_PARTY_NOTICES.md), with corners
  # from the radius scale. `soft` and `frame` draw their inner square in `::after`.
  @inner "isolate after:absolute after:-z-10 after:inset-(--tile-inset) after:border"

  @styles [
    base:
      "relative inline-flex shrink-0 items-center justify-center align-middle " <>
        "[&_svg]:pointer-events-none [&_svg]:shrink-0",
    variants: [
      variant: %{
        "outline" => "border bg-background",
        "raised" => "border-2 border-background bg-muted shadow-sm",
        "soft" =>
          @inner <> " bg-current/10 text-primary after:border-current/20 after:bg-current/5",
        "solid" => "bg-primary text-primary-foreground",
        "frame" =>
          @inner <> " border bg-muted/50 after:border-border after:bg-card after:shadow-xs"
      },
      size: %{
        "xs" => "size-6 rounded-xs [--tile-inset:2px] after:rounded-xs [&_svg]:size-3.5",
        "sm" => "size-8 rounded-sm [--tile-inset:2px] after:rounded-xs [&_svg]:size-4",
        "default" => "size-10 rounded-md [--tile-inset:3px] after:rounded-sm [&_svg]:size-5",
        "lg" => "size-12 rounded-lg [--tile-inset:3px] after:rounded-md [&_svg]:size-6",
        "xl" => "size-14 rounded-xl [--tile-inset:4px] after:rounded-lg [&_svg]:size-7"
      },
      # The movement itself is `data-hover` in `moja_ui.css`.
      hover: %{
        "none" => "",
        "grow" => "transition-[scale] duration-(--motion-base) ease-enter",
        "tilt" => ""
      }
    ],
    defaults: [variant: "outline", size: "default", hover: "none"]
  ]

  @tones %{
    "primary" => "text-primary",
    "success" => "text-success",
    "warning" => "text-warning",
    "info" => "text-info",
    "destructive" => "text-destructive"
  }

  @solid_tones %{
    "primary" => "bg-primary text-primary-foreground",
    "success" => "bg-success text-success-foreground",
    "destructive" => "bg-destructive text-white dark:bg-destructive/60"
  }

  attr :variant, :string, default: "outline", values: ~w(outline raised soft solid frame)
  attr :size, :string, default: "default", values: ~w(xs sm default lg xl)

  attr :tone, :string,
    default: nil,
    values: [nil | ~w(primary success warning info destructive)],
    doc: "A colour of the theme. `solid` takes `primary`, `success` and `destructive`."

  attr :hover, :string,
    default: "none",
    values: ~w(none grow tilt),
    doc: "Movement under the pointer: the tile grows a little, or its icon turns a little."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "One icon, or one or two letters."

  def icon_tile(assigns) do
    assigns =
      assign(
        assigns,
        :classes,
        cn([variants(@styles, assigns), tone(assigns.variant, assigns.tone), assigns.class])
      )

    ~H"""
    <span
      data-slot="icon-tile"
      data-variant={@variant}
      data-hover={@hover != "none" && @hover}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </span>
    """
  end

  defp tone(_variant, nil), do: nil
  defp tone("solid", tone), do: fetch!(@solid_tones, "solid", tone)
  defp tone(variant, tone), do: fetch!(@tones, variant, tone)

  defp fetch!(tones, variant, tone) do
    Map.get(tones, tone) ||
      raise ArgumentError,
            "<.icon_tile variant=#{inspect(variant)}> has no tone #{inspect(tone)}; " <>
              "use one of #{inspect(Map.keys(tones))}"
  end
end
