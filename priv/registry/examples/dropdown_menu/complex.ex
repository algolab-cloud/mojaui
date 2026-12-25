defmodule MojaUI.Examples.DropdownMenu.Complex do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Button
  import MojaUI.Components.DropdownMenuExtras
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Complete menu")

  def description,
    do:
      dgettext(
        "examples",
        "Labels, groups, icons, shortcuts, a submenu and a destructive item together."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.dropdown_menu id="menu-complex">
        <.dropdown_menu_trigger>
          <.button variant="outline">{dgettext("examples", "Conversation")}</.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content align="start" class="w-56">
          <.dropdown_menu_group>
            <.dropdown_menu_label>{dgettext("examples", "This conversation")}</.dropdown_menu_label>
            <.dropdown_menu_item>
              <.icon name="user" />{dgettext("examples", "Assign to me")}
              <.dropdown_menu_shortcut>{"⌘A"}</.dropdown_menu_shortcut>
            </.dropdown_menu_item>
            <.dropdown_menu_item>
              <.icon name="mail" />{dgettext("examples", "Mark as unread")}
            </.dropdown_menu_item>
            <.dropdown_menu_sub>
              <.dropdown_menu_sub_trigger>
                <.icon name="users" />{dgettext("examples", "Hand to a team")}
              </.dropdown_menu_sub_trigger>
              <.dropdown_menu_sub_content class="w-40">
                <.dropdown_menu_item>{dgettext("examples", "Sales")}</.dropdown_menu_item>
                <.dropdown_menu_item>{dgettext("examples", "Support")}</.dropdown_menu_item>
              </.dropdown_menu_sub_content>
            </.dropdown_menu_sub>
          </.dropdown_menu_group>
          <.dropdown_menu_separator />
          <.dropdown_menu_item disabled>
            <.icon name="download" />{dgettext("examples", "Export")}
          </.dropdown_menu_item>
          <.dropdown_menu_item variant="destructive">
            <.icon name="circle-x" />{dgettext("examples", "Delete")}
          </.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
    </div>
    """
  end
end
