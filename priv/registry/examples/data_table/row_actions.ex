defmodule MojaUI.Examples.DataTable.RowActions do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DataTable
  import MojaUI.Components.Button
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Row actions")

  def description,
    do: dgettext("examples", "A menu at the end of each row.")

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
      <.data_table id="data-table-row-actions" label={dgettext("examples", "Team")} rows={members()}>
        <:col :let={m} label={dgettext("examples", "Name")} class="font-medium">{m.name}</:col>
        <:col :let={m} label={dgettext("examples", "Role")}>{role(m.role)}</:col>
        <:col :let={m} label={dgettext("examples", "Paid")} align="end">{money(m.paid)}</:col>
        <:action :let={m}>
          <.dropdown_menu id={"data-table-actions-#{m.id}"}>
            <.dropdown_menu_trigger>
              <.button
                variant="ghost"
                size="icon-sm"
                label={dgettext("examples", "Actions for %{name}", name: m.name)}
              ><.icon name="ellipsis" /></.button>
            </.dropdown_menu_trigger>
            <.dropdown_menu_content align="end">
              <.dropdown_menu_item>{dgettext("examples", "View")}</.dropdown_menu_item>
              <.dropdown_menu_item variant="destructive">
                {dgettext("examples", "Remove")}
              </.dropdown_menu_item>
            </.dropdown_menu_content>
          </.dropdown_menu>
        </:action>
      </.data_table>
    </div>
    """
  end
end
