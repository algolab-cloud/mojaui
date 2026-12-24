defmodule MojaUI.Examples.DataTable.States do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "Loading, failed, empty and rows")

  def description,
    do: dgettext("examples", "Loading, failed, empty and filled.")

  def mount(socket),
    do: {:ok, assign(socket, tick: 0, state: "empty", table: TableQuery.new(page_size: 5))}

  def handle_event("show", %{"state" => state}, socket),
    do: {:noreply, assign(socket, :state, state)}

  def handle_event("retry", _params, socket), do: {:noreply, assign(socket, :state, "rows")}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col gap-4 p-6">
      <div class="flex flex-wrap gap-2">
        <.button
          :for={{state, name} <- states()}
          id={"show-" <> state}
          size="sm"
          variant={if state == @state, do: "default", else: "outline"}
          aria-pressed={to_string(state == @state)}
          phx-click="show"
          phx-value-state={state}
          phx-target={@myself}
        >
          {name}
        </.button>
      </div>
      <.data_table
        id="state-calls"
        label={dgettext("examples", "Calls")}
        rows={if @state == "rows", do: [%{id: 1, from: "Amina", length: "2:14"}], else: []}
        query={@table}
        loading={@state == "loading"}
        error={@state == "error"}
        on_retry="retry"
        target={@myself}
      >
        <:col :let={c} label={dgettext("examples", "Caller")}>{c.from}</:col>
        <:col :let={c} label={dgettext("examples", "Length")} align="end">{c.length}</:col>
        <:empty
          icon="phone"
          title={dgettext("examples", "No calls yet")}
          description={dgettext("examples", "Calls to your number will show up here.")}
        >
          <.button variant="outline">{dgettext("examples", "Make a test call")}</.button>
        </:empty>
      </.data_table>
    </div>
    """
  end

  defp states do
    [
      {"rows", dgettext("examples", "Rows")},
      {"empty", dgettext("examples", "Empty")},
      {"error", dgettext("examples", "Failed")},
      {"loading", dgettext("examples", "Loading")}
    ]
  end
end
