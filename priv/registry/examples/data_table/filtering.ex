defmodule MojaUI.Examples.DataTable.Filtering do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DataTable
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Filtering")

  def description,
    do: dgettext("examples", "The server filters the rows while the person types.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, term: "")}

  def handle_event("filter", %{"term" => term}, socket),
    do: {:noreply, assign(socket, :term, term)}

  defp matching(term),
    do: Enum.filter(members(), &String.contains?(String.downcase(&1.name), String.downcase(term)))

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
      <form id="data-table-filter-form" phx-change="filter" phx-submit="filter" phx-target={@myself}>
        <.input
          name="term"
          value={@term}
          aria-label={dgettext("examples", "Filter by name")}
          placeholder={dgettext("examples", "Filter by name…")}
          phx-debounce="200"
          class="max-w-xs"
        />
      </form>
      <.data_table
        id="data-table-filtering"
        label={dgettext("examples", "Team")}
        rows={matching(@term)}
      >
        <:col :let={m} label={dgettext("examples", "Name")} class="font-medium">{m.name}</:col>
        <:col :let={m} label={dgettext("examples", "Role")}>{role(m.role)}</:col>
        <:col :let={m} label={dgettext("examples", "Paid")} align="end">{money(m.paid)}</:col>
        <:empty title={dgettext("examples", "Nobody matches")} />
      </.data_table>
    </div>
    """
  end
end
