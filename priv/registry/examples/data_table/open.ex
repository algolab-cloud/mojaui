defmodule MojaUI.Examples.DataTable.Open do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DataTable

  @contacts [
    %{id: 1, name: "Amina", phone: "0712 000 001", calls: 12},
    %{id: 2, name: "Baraka", phone: "0712 000 002", calls: 7},
    %{id: 3, name: "Chausiku", phone: "0712 000 003", calls: 3}
  ]

  @impl true
  def title, do: dgettext("examples", "Open a row")

  # A plain table: no `query`, so no sorting, selection or pager. `row_link` puts
  # a link in the name, which `Tab` reaches and `Enter` follows; a click on the
  # other cells goes to the same place. The path here is the example's own, with
  # the language and the theme that came in the URL.
  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)
    params = socket.assigns[:query] || %{}
    opened = Enum.find(@contacts, &(to_string(&1.id) == params["open"]))
    {:ok, assign(socket, params: params, opened: opened, contacts: @contacts)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col gap-4 p-6">
      <.data_table
        id="contacts"
        label={dgettext("examples", "Contacts")}
        rows={@contacts}
        row_link={&path(@params, &1)}
      >
        <:col :let={c} label={dgettext("examples", "Name")} class="font-medium">{c.name}</:col>
        <:col :let={c} label={dgettext("examples", "Phone")}>{c.phone}</:col>
        <:col :let={c} label={dgettext("examples", "Calls")} align="end">{c.calls}</:col>
      </.data_table>
      <p :if={@opened} id="opened" role="status" class="text-sm text-muted-foreground">
        {dgettext("examples", "Opened %{name}", name: @opened.name)}
      </p>
    </div>
    """
  end

  defp path(params, contact) do
    "/examples/data_table/open?" <>
      URI.encode_query(Map.put(Map.drop(params, ["open"]), "open", contact.id))
  end
end
