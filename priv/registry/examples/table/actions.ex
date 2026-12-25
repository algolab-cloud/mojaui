defmodule MojaUI.Examples.Table.Actions do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Table

  def title, do: dgettext("examples", "Row actions")

  def description,
    do: dgettext("examples", "A menu at the end of each row.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-lg">
      <.table label={dgettext("examples", "Products")}>
        <.table_header>
          <.table_row>
            <.table_head>{dgettext("examples", "Product")}</.table_head>
            <.table_head class="text-end">{dgettext("examples", "Price")}</.table_head>
            <.table_head class="w-12">
              <span class="sr-only">{dgettext("examples", "Actions")}</span>
            </.table_head>
          </.table_row>
        </.table_header>
        <.table_body>
          <.table_row :for={
            {key, name, price} <- [
              {"mug", dgettext("examples", "Ceramic mug"), "12,000"},
              {"tote", dgettext("examples", "Cotton tote"), "18,500"},
              {"pad", dgettext("examples", "Notepad"), "3,000"}
            ]
          }>
            <.table_cell class="font-medium">{name}</.table_cell>
            <.table_cell class="text-end tabular-nums">{price}</.table_cell>
            <.table_cell>
              <.dropdown_menu id={"#{@id}-#{key}"}>
                <.dropdown_menu_trigger>
                  <button
                    type="button"
                    aria-label={dgettext("examples", "Actions for %{name}", name: name)}
                    class="inline-flex size-8 items-center justify-center rounded-md hover:bg-accent"
                  >
                    <.icon name="ellipsis" />
                  </button>
                </.dropdown_menu_trigger>
                <.dropdown_menu_content align="end">
                  <.dropdown_menu_item>{dgettext("examples", "Edit")}</.dropdown_menu_item>
                  <.dropdown_menu_item>{dgettext("examples", "Duplicate")}</.dropdown_menu_item>
                  <.dropdown_menu_separator />
                  <.dropdown_menu_item variant="destructive">
                    {dgettext("examples", "Delete")}
                  </.dropdown_menu_item>
                </.dropdown_menu_content>
              </.dropdown_menu>
            </.table_cell>
          </.table_row>
        </.table_body>
      </.table>
    </div>
    """
  end
end
