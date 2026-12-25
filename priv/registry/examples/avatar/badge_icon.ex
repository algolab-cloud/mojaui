defmodule MojaUI.Examples.Avatar.BadgeIcon do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Badge with an icon")

  def description,
    do: dgettext("examples", "A small icon in the badge says what it means.")

  # A small drawing made here, so the example needs no network.
  defp picture(hue) do
    svg =
      ~s|<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">| <>
        ~s|<rect width="64" height="64" fill="hsl(#{hue} 25% 60%)"/>| <>
        ~s|<circle cx="32" cy="25" r="11" fill="hsl(#{hue} 30% 90%)"/>| <>
        ~s|<path d="M10 64c2-14 12-22 22-22s20 8 22 22z" fill="hsl(#{hue} 30% 90%)"/></svg>|

    "data:image/svg+xml," <> URI.encode(svg, &URI.char_unreserved?/1)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-6 p-6">
      <div class="relative inline-flex">
        <.avatar size="lg">
          <.avatar_image src={picture(160)} alt={dgettext("examples", "Baraka Mushi, verified")} />
          <.avatar_fallback>{"BM"}</.avatar_fallback>
        </.avatar>
        <span class="absolute end-0 bottom-0 flex size-4 items-center justify-center rounded-full bg-primary text-primary-foreground ring-2 ring-background">
          <.icon name="check" class="size-3" />
        </span>
      </div>
      <div class="relative inline-flex">
        <.avatar size="lg">
          <.avatar_image src={picture(25)} alt={dgettext("examples", "Neema Kileo, add a photo")} />
          <.avatar_fallback>{"NK"}</.avatar_fallback>
        </.avatar>
        <span class="absolute end-0 bottom-0 flex size-4 items-center justify-center rounded-full bg-primary text-primary-foreground ring-2 ring-background">
          <.icon name="plus" class="size-3" />
        </span>
      </div>
    </div>
    """
  end
end
