defmodule MojaUI.Examples.DataTable.Formatting do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DataTable
  import MojaUI.Components.Badge

  def title, do: dgettext("examples", "Cell formatting")

  def description,
    do: dgettext("examples", "Money, badges and alignment are whatever each column renders.")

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
      <.data_table id="data-table-formatting" label={dgettext("examples", "Team")} rows={members()}>
        <:col :let={m} label={dgettext("examples", "Name")} class="font-medium">{m.name}</:col>
        <:col :let={m} label={dgettext("examples", "Role")}>
          <.badge variant="secondary">{role(m.role)}</.badge>
        </:col>
        <:col :let={m} label={dgettext("examples", "Paid")} align="end">
          <span class={["tabular-nums", m.paid == 0 && "text-muted-foreground"]}>{money(m.paid)}</span>
        </:col>
      </.data_table>
    </div>
    """
  end
end
