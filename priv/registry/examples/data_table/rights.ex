defmodule MojaUI.Examples.DataTable.Rights do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  @roles ~w(manager cashier viewer)

  def title, do: dgettext("examples", "Rights by role")

  def description,
    do:
      dgettext(
        "examples",
        "A switch for each role. A role that cannot see payments cannot refund them, and the server says so."
      )

  def mount(socket) do
    rights = [
      %{id: "see_orders", area: "orders", manager: true, cashier: true, viewer: true},
      %{id: "edit_orders", area: "orders", manager: true, cashier: true, viewer: false},
      %{id: "see_payments", area: "money", manager: true, cashier: true, viewer: false},
      %{id: "refund", area: "money", manager: true, cashier: false, viewer: false}
    ]

    {:ok, assign(socket, table: TableQuery.new(), rights: rights)}
  end

  def handle_event("edit", params, socket) do
    %{rights: rights, table: table} = socket.assigns
    now = &on?(rights, table, &1, &2)

    {:noreply, assign(socket, table: TableQuery.edit(table, params, &check(now, &1, &2, &3)))}
  end

  def handle_event("discard", _params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.discard/1)}

  def handle_event("save", _params, socket) do
    %{rights: rights, table: table} = socket.assigns

    rights =
      for right <- rights do
        Map.merge(right, %{
          manager: on?(rights, table, right.id, "manager"),
          cashier: on?(rights, table, right.id, "cashier"),
          viewer: on?(rights, table, right.id, "viewer")
        })
      end

    {:noreply, assign(socket, rights: rights, table: TableQuery.discard(table))}
  end

  defp check(now, "refund", role, "true") when role in @roles do
    if now.("see_payments", role),
      do: {:ok, true},
      else: {:error, dgettext("examples", "First let this role see payments.")}
  end

  defp check(_now, _right, role, text) when role in @roles and text in ~w(true false),
    do: {:ok, text == "true"}

  defp check(_now, _right, _role, _text),
    do: {:error, dgettext("examples", "This cannot be changed.")}

  # What is chosen now: the draft, or what is stored.
  defp on?(rights, table, id, role) do
    right = Enum.find(rights, &(&1.id == id))
    stored = right && Map.fetch!(right, String.to_existing_atom(role))
    get_in(TableQuery.changes(table), [id, role]) |> then(&if(&1 == nil, do: stored, else: &1))
  end

  defp name("see_orders"), do: dgettext("examples", "See orders")
  defp name("edit_orders"), do: dgettext("examples", "Change orders")
  defp name("see_payments"), do: dgettext("examples", "See payments")
  defp name("refund"), do: dgettext("examples", "Give money back")

  defp area("orders"), do: dgettext("examples", "Orders")
  defp area("money"), do: dgettext("examples", "Money")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.data_table
        id="rights"
        label={dgettext("examples", "Rights by role")}
        rows={@rights}
        query={@table}
        group_by={:area}
        on_edit="edit"
        on_save="save"
        on_discard="discard"
        target={@myself}
      >
        <:group :let={g}>{area(g.key)}</:group>
        <:col :let={r} label={dgettext("examples", "Right")}>{name(r.id)}</:col>
        <:col
          label={dgettext("examples", "Manager")}
          key="manager"
          editable="switch"
          align="center"
        >
        </:col>
        <:col
          label={dgettext("examples", "Cashier")}
          key="cashier"
          editable="switch"
          align="center"
        >
        </:col>
        <:col label={dgettext("examples", "Viewer")} key="viewer" editable="switch" align="center">
        </:col>
      </.data_table>
    </div>
    """
  end
end
