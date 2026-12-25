defmodule MojaUI.Examples.DropdownMenu.Avatar do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Button
  import MojaUI.Components.Avatar
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "From an avatar")

  def description,
    do: dgettext("examples", "The account menu behind a person's initials.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.dropdown_menu id="menu-avatar">
        <.dropdown_menu_trigger>
          <.button
            variant="ghost"
            size="icon"
            class="rounded-full"
            label={"AJ · " <> dgettext("examples", "Open account menu")}
          ><.avatar>
            <.avatar_fallback>{"AJ"}</.avatar_fallback>
          </.avatar></.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content align="start" class="w-52">
          <.dropdown_menu_label>{"Amina Juma"}</.dropdown_menu_label>
          <.dropdown_menu_separator />
          <.dropdown_menu_item>
            <.icon name="user" />{dgettext("examples", "Profile")}
          </.dropdown_menu_item>
          <.dropdown_menu_item>
            <.icon name="bell" />{dgettext("examples", "Notifications")}
          </.dropdown_menu_item>
          <.dropdown_menu_separator />
          <.dropdown_menu_item>
            <.icon name="log-out" />{dgettext("examples", "Sign out")}
          </.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
    </div>
    """
  end
end
