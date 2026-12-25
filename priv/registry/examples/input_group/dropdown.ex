defmodule MojaUI.Examples.InputGroup.Dropdown do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Dropdown")

  def description,
    do: dgettext("examples", "A menu inside the box narrows what the input searches.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm p-2">
      <.input_group>
        <.input_group_input
          name="find"
          aria-label={dgettext("examples", "Search")}
          placeholder={dgettext("examples", "Search…")}
        />
        <.input_group_addon align="inline-end">
          <.dropdown_menu id={"#{@id}-scope"}>
            <.dropdown_menu_trigger>
              <button
                type="button"
                class="inline-flex h-6 items-center gap-1 rounded-xs px-2 text-sm text-muted-foreground hover:bg-accent hover:text-accent-foreground"
              >
                {dgettext("examples", "Orders")}<.icon name="chevron-down" class="size-3.5" />
              </button>
            </.dropdown_menu_trigger>
            <.dropdown_menu_content align="end">
              <.dropdown_menu_item>{dgettext("examples", "Orders")}</.dropdown_menu_item>
              <.dropdown_menu_item>{dgettext("examples", "Customers")}</.dropdown_menu_item>
              <.dropdown_menu_item>{dgettext("examples", "Products")}</.dropdown_menu_item>
            </.dropdown_menu_content>
          </.dropdown_menu>
        </.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
