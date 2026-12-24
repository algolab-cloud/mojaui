defmodule MojaUI.Examples.DataTable.Patch do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  @contacts ~w(Amina Baraka Chausiku Daudi Eshe Faraji Goma Hadija Imara)

  def title, do: dgettext("examples", "Sort and page in the URL")

  def description,
    do: dgettext("examples", "The sort and page are kept in the URL.")

  # The headers and the pager are links that patch. The LiveView hands the query
  # string down, and `put_params/2` reads the sort and the page from it. The rows
  # are one page, as a database would give them, so the table gets `total`.
  def update(assigns, socket) do
    socket = assign(socket, assigns)
    params = socket.assigns[:query] || %{}
    table = TableQuery.new(page_size: 4, sort_by: "name", sort_keys: ~w(name))
    table = TableQuery.put_params(table, params)

    all = for {name, n} <- Enum.with_index(@contacts, 1), do: %{id: n, name: name, calls: n * 3}
    {rows, info} = TableQuery.page(table, all)
    {:ok, assign(socket, params: params, table: table, rows: rows, total: info.total)}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.data_table
        id="contacts"
        label={dgettext("examples", "Contacts")}
        rows={@rows}
        total={@total}
        query={@table}
        patch={&url(@params, &1)}
      >
        <:col :let={c} label={dgettext("examples", "Name")} sort_key="name" class="font-medium">
          {c.name}
        </:col>
        <:col :let={c} label={dgettext("examples", "Calls")} align="end">{c.calls}</:col>
        <:action :let={c}>
          <.button
            variant="ghost"
            size="sm"
            aria-label={dgettext("examples", "Edit %{name}", name: c.name)}
          >
            {dgettext("examples", "Edit")}
          </.button>
        </:action>
      </.data_table>
    </div>
    """
  end

  # Keeps what else is in the query string, such as the language.
  defp url(params, query) do
    "?" <>
      (params
       |> Map.drop(~w(sort dir page))
       |> Map.merge(TableQuery.to_params(query))
       |> URI.encode_query())
  end
end
