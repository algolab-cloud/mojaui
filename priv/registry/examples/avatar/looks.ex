defmodule MojaUI.Examples.Avatar.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar

  def title, do: dgettext("examples", "Shapes, rings and overlap")

  def description,
    do:
      dgettext(
        "examples",
        "Square for a team, a ring for the person whose turn it is, and four ways to overlap."
      )

  defp people do
    [
      {dgettext("examples", "Amina Juma"), 215},
      {dgettext("examples", "Baraka Mushi"), 160},
      {dgettext("examples", "Neema Kileo"), 25}
    ]
  end

  # A small drawing made here, so the example needs no network.
  defp picture(hue) do
    svg =
      ~s|<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">| <>
        ~s|<rect width="64" height="64" fill="hsl(#{hue} 25% 60%)"/>| <>
        ~s|<circle cx="32" cy="25" r="11" fill="hsl(#{hue} 30% 90%)"/>| <>
        ~s|<path d="M10 64c2-14 12-22 22-22s20 8 22 22z" fill="hsl(#{hue} 30% 90%)"/></svg>|

    "data:image/svg+xml," <> URI.encode(svg, &URI.char_unreserved?/1)
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid justify-items-center gap-6 p-2">
      <div class="flex items-center gap-6">
        <.avatar size="lg" shape="square">
          <.avatar_fallback>{"T1"}</.avatar_fallback>
        </.avatar>
        <.avatar size="lg" shape="square" status="online">
          <.avatar_fallback>{"T2"}</.avatar_fallback>
        </.avatar>
        <.avatar size="lg" ring="primary">
          <.avatar_fallback>{"AJ"}</.avatar_fallback>
        </.avatar>
        <.avatar size="lg" ring="success">
          <.avatar_fallback>{"BM"}</.avatar_fallback>
        </.avatar>
      </div>
      <div class="flex flex-wrap items-center justify-center gap-6">
        <.avatar_group :for={spacing <- ["tight", "default", "loose", "none"]} spacing={spacing}>
          <.avatar :for={{name, hue} <- people()}>
            <.avatar_image src={picture(hue)} alt={name} />
          </.avatar>
        </.avatar_group>
      </div>
    </div>
    """
  end
end
