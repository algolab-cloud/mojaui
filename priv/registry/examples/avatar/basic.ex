defmodule MojaUI.Examples.Avatar.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar

  def title, do: dgettext("examples", "Basic")

  def description,
    do: dgettext("examples", "A picture with initials behind it for when it cannot load.")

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
    <div id={@id} class="flex items-center gap-4 p-6">
      <.avatar>
        <.avatar_image src={picture(215)} alt="Amina Juma" />
        <.avatar_fallback>{"AJ"}</.avatar_fallback>
      </.avatar>
      <.avatar>
        <.avatar_fallback>{"BM"}</.avatar_fallback>
      </.avatar>
      <div class="flex items-center gap-3">
        <.avatar size="lg">
          <.avatar_image src={picture(25)} alt="Neema Kileo" />
          <.avatar_fallback>{"NK"}</.avatar_fallback>
        </.avatar>
        <div class="text-sm leading-tight">
          <p class="font-medium">{"Neema Kileo"}</p>
          <p class="text-muted-foreground">{dgettext("examples", "Support lead")}</p>
        </div>
      </div>
    </div>
    """
  end
end
