defmodule MojaUI.Examples.DataTable.Visibility do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DataTable
  import MojaUI.Components.Button
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.DropdownMenuExtras
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Column visibility")

  def description,
    do: dgettext("examples", "A menu chooses which columns show.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, columns: ["role", "paid"])}

  def handle_event("column", %{"value" => value, "checked" => checked}, socket) do
    columns = List.delete(socket.assigns.columns, value)
    columns = if checked in [true, "true"], do: [value | columns], else: columns
    {:noreply, assign(socket, :columns, columns)}
  end

  defp members do
    [
      %{id: 1, name: "Amina Juma", role: "admin", paid: 45_000},
      %{id: 2, name: "Baraka Mushi", role: "agent", paid: 120_000},
      %{id: 3, name: "Neema Kileo", role: "agent", paid: 0},
      %{id: 4, name: "Juma Salim", role: "owner", paid: 980_500}
    ]
  end

  defp role("owner"), do: dgettext("examples", "Owner")
  defp role("admin"), do: dgettext("examples", "Admin")
  defp role("agent"), do: dgettext("examples", "Agent")

  defp money(amount),
    do: "TZS " <> (amount |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ","))

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full gap-4 p-6">
      <.dropdown_menu id="data-table-columns">
        <.dropdown_menu_trigger>
          <.button variant="outline" size="sm" class="justify-self-end">{dgettext(
            "examples",
            "Columns"
          )}<.icon name="chevron-down" /></.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content align="end">
          <.dropdown_menu_checkbox_item
            value="role"
            checked={"role" in @columns}
            on_change="column"
            target={@myself}
          >
            {dgettext("examples", "Role")}
          </.dropdown_menu_checkbox_item>
          <.dropdown_menu_checkbox_item
            value="paid"
            checked={"paid" in @columns}
            on_change="column"
            target={@myself}
          >
            {dgettext("examples", "Paid")}
          </.dropdown_menu_checkbox_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
      <.data_table id="data-table-visibility" label={dgettext("examples", "Team")} rows={members()}>
        <:col :let={m} label={dgettext("examples", "Name")} class="font-medium">{m.name}</:col>
        <:col :let={m} :if={"role" in @columns} label={dgettext("examples", "Role")}>
          {role(m.role)}
        </:col>
        <:col :let={m} :if={"paid" in @columns} label={dgettext("examples", "Paid")} align="end">
          {money(m.paid)}
        </:col>
      </.data_table>
    </div>
    """
  end
end
