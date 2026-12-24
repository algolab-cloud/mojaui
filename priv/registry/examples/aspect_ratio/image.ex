defmodule MojaUI.Examples.AspectRatio.Image do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AspectRatio

  def title, do: dgettext("examples", "Image, 16/9")

  def description,
    do:
      dgettext("examples", "A picture held at 16 by 9 while it loads, so the page does not jump.")

  # A picture drawn in the page, so the example needs no network.
  defp picture do
    svg =
      ~s|<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 90" preserveAspectRatio="xMidYMid slice">| <>
        ~s|<rect width="160" height="90" fill="hsl(215 25% 62%)"/>| <>
        ~s|<circle cx="120" cy="25" r="10" fill="hsl(45 90% 85%)"/>| <>
        ~s|<path d="M0 90 50 40l30 30 25-20 55 40z" fill="hsl(215 30% 38%)"/></svg>|

    "data:image/svg+xml," <> URI.encode(svg, &URI.char_unreserved?/1)
  end

  def render(assigns) do
    assigns = assign(assigns, :picture, picture())

    ~H"""
    <div id={@id} class="w-full max-w-md p-6">
      <.aspect_ratio ratio="16/9" class="overflow-hidden rounded-lg bg-muted">
        <img
          src={@picture}
          alt={dgettext("examples", "Hills under a pale sun")}
          class="size-full object-cover"
        />
      </.aspect_ratio>
    </div>
    """
  end
end
