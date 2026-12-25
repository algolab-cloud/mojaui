defmodule MojaUI.Examples.Item.Dropdown do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Item

  def title, do: dgettext("examples", "Dropdown")

  def description,
    do: dgettext("examples", "A menu in the actions of a row.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.item variant="outline">
        <.item_content>
          <.item_title>{dgettext("examples", "Invoice 1042")}</.item_title>
          <.item_description>{dgettext("examples", "Due on Friday.")}</.item_description>
        </.item_content>
        <.item_actions>
          <.dropdown_menu id={"#{@id}-menu"}>
            <.dropdown_menu_trigger>
              <button
                type="button"
                aria-label={dgettext("examples", "Invoice actions")}
                class="inline-flex size-8 items-center justify-center rounded-md hover:bg-accent"
              >
                <.icon name="ellipsis" />
              </button>
            </.dropdown_menu_trigger>
            <.dropdown_menu_content align="end">
              <.dropdown_menu_item>{dgettext("examples", "Send a reminder")}</.dropdown_menu_item>
              <.dropdown_menu_item>{dgettext("examples", "Download")}</.dropdown_menu_item>
              <.dropdown_menu_separator />
              <.dropdown_menu_item variant="destructive">
                {dgettext("examples", "Cancel invoice")}
              </.dropdown_menu_item>
            </.dropdown_menu_content>
          </.dropdown_menu>
        </.item_actions>
      </.item>
    </div>
    """
  end
end
