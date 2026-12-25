defmodule MojaUI.Examples.Attachment.Image do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Attachment

  def title, do: dgettext("examples", "Images")

  def description,
    do:
      dgettext(
        "examples",
        "variant=\"image\" shows the picture itself, as a tile above its name."
      )

  # A small landscape drawn here, so the example needs no network.
  defp scene(hue) do
    svg =
      ~s|<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 120">| <>
        ~s|<rect width="160" height="120" fill="hsl(#{hue} 40% 82%)"/>| <>
        ~s|<circle cx="118" cy="34" r="16" fill="hsl(#{hue} 60% 94%)"/>| <>
        ~s|<path d="M0 120 52 52l34 44 22-26 52 50z" fill="hsl(#{hue} 28% 42%)"/></svg>|

    "data:image/svg+xml," <> URI.encode(svg, &URI.char_unreserved?/1)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full min-w-0 p-6">
      <.attachment_group aria-label={dgettext("examples", "Photos")}>
        <.attachment
          :for={{name, hue} <- [{"hill.jpg", 205}, {"farm.jpg", 140}, {"sunset.jpg", 30}]}
          orientation="vertical"
        >
          <.attachment_media variant="image"><img src={scene(hue)} alt="" /></.attachment_media>
          <.attachment_content>
            <.attachment_title>{name}</.attachment_title>
            <.attachment_description>{"JPG"}</.attachment_description>
          </.attachment_content>
          <.attachment_trigger label={dgettext("examples", "Open %{name}", name: name)} />
        </.attachment>
      </.attachment_group>
    </div>
    """
  end
end
