defmodule MojaUI.Examples.DataTable.Open do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DataTable

  @contacts [
    %{id: 1, name: "Amina", phone: "0712 000 001", calls: 12},
    %{id: 2, name: "Baraka", phone: "0712 000 002", calls: 7},
    %{id: 3, name: "Chausiku", phone: "0712 000 003", calls: 3}
  ]

  def title, do: dgettext("examples", "Open a row")

  def description,
    do: dgettext("examples", "Each row opens its record.")

  # A plain table: no `query`, so no sorting, selection or pager. `row_link` puts
  # a link in the name, which `Tab` reaches and `Enter` follows; a click on the
  # other cells goes to the same place. In your app it is one route, such as
  # `row_link={&"/contacts/#{&1.id}"}`; here it is the page the example is on.
  def update(assigns, socket) do
    socket = assign(socket, assigns)
    params = socket.assigns[:query] || %{}
    opened = Enum.find(@contacts, &(to_string(&1.id) == params["open"]))

    page =
      if socket.view == MojaUIDocsWeb.ComponentLive,
        do: "/components/data_table",
        else: "/examples/data_table/open"

    {:ok, assign(socket, page: page, params: params, opened: opened, contacts: @contacts)}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col gap-4 p-6">
      <.data_table
        id="people"
        label={dgettext("examples", "Contacts")}
        rows={@contacts}
        row_link={&path(@page, @params, &1)}
      >
        <:col :let={c} label={dgettext("examples", "Name")} class="font-medium">{c.name}</:col>
        <:col :let={c} label={dgettext("examples", "Phone number")}>{c.phone}</:col>
        <:col :let={c} label={dgettext("examples", "Calls")} align="end">{c.calls}</:col>
      </.data_table>
      <p :if={@opened} id="opened-person" role="status" class="text-sm text-muted-foreground">
        {dgettext("examples", "Opened %{name}", name: @opened.name)}
      </p>
    </div>
    """
  end

  defp path(page, params, contact),
    do: page <> "?" <> URI.encode_query(Map.put(params, "open", contact.id))
end
