defmodule MojaUI.Examples.Avatar.Badge do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar

  def title, do: dgettext("examples", "With a badge")

  def description,
    do: dgettext("examples", "A dot over the corner shows that someone is available.")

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
      <div
        :for={{size, dot} <- [{"sm", "size-2"}, {"default", "size-2.5"}, {"lg", "size-3"}]}
        class="relative inline-flex"
      >
        <.avatar size={size}>
          <.avatar_image src={picture(215)} alt={dgettext("examples", "Amina Juma, available")} />
          <.avatar_fallback>{"AJ"}</.avatar_fallback>
        </.avatar>
        <span
          class={["absolute end-0 bottom-0 rounded-full bg-success ring-2 ring-background", dot]}
          aria-hidden="true"
        ></span>
      </div>
    </div>
    """
  end
end
