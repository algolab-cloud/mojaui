defmodule MojaUI.Examples.Avatar.GroupCount do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar

  def title, do: dgettext("examples", "Group with a count")

  def description,
    do: dgettext("examples", "The count at the end says how many more there are.")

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
    <div id={@id} class="p-6">
      <.avatar_group>
        <.avatar>
          <.avatar_image src={picture(215)} alt="Amina Juma" />
          <.avatar_fallback>{"AJ"}</.avatar_fallback>
        </.avatar>
        <.avatar>
          <.avatar_image src={picture(160)} alt="Baraka Mushi" />
          <.avatar_fallback>{"BM"}</.avatar_fallback>
        </.avatar>
        <.avatar>
          <.avatar_image src={picture(25)} alt="Neema Kileo" />
          <.avatar_fallback>{"NK"}</.avatar_fallback>
        </.avatar>
        <.avatar_group_count>+8</.avatar_group_count>
      </.avatar_group>
    </div>
    """
  end
end
