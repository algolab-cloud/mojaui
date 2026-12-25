defmodule MojaUI.Examples.Avatar.Dropdown do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "As a menu button")

  def description,
    do: dgettext("examples", "The avatar opens the account menu.")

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
      <.dropdown_menu id="avatar-menu">
        <.dropdown_menu_trigger>
          <.button
            variant="ghost"
            size="icon"
            class="rounded-full"
            label={"AJ · " <> dgettext("examples", "Open account menu")}
          >
            <.avatar>
              <.avatar_image src={picture(215)} alt="Amina Juma" />
              <.avatar_fallback>{"AJ"}</.avatar_fallback>
            </.avatar>
          </.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content align="start" class="w-48">
          <.dropdown_menu_label>{"Amina Juma"}</.dropdown_menu_label>
          <.dropdown_menu_separator />
          <.dropdown_menu_item>{dgettext("examples", "Profile")}</.dropdown_menu_item>
          <.dropdown_menu_item>{dgettext("examples", "Settings")}</.dropdown_menu_item>
          <.dropdown_menu_separator />
          <.dropdown_menu_item>{dgettext("examples", "Sign out")}</.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
    </div>
    """
  end
end
