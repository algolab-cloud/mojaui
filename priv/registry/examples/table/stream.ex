defmodule MojaUI.Examples.Table.Stream do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Table

  def title, do: dgettext("examples", "Rows from a stream")

  def description,
    do:
      dgettext(
        "examples",
        "New rows are added with a LiveView stream; the rows already there are not sent again."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-3">
      <.button
        variant="outline"
        size="sm"
        class="justify-self-start"
        phx-click="add"
        phx-target={@myself}
      >{dgettext("examples", "Add a call")}</.button>
      <.table label={dgettext("examples", "Calls")}>
        <.table_header>
          <.table_row>
            <.table_head>{dgettext("examples", "Call")}</.table_head>
            <.table_head class="text-end">{dgettext("examples", "Minutes")}</.table_head>
          </.table_row>
        </.table_header>
        <.table_body id={"#{@id}-rows"} phx-update="stream">
          <.table_row :for={{dom_id, call} <- @streams.calls} id={dom_id}>
            <.table_cell>{dgettext("examples", "Call %{n}", n: call.id)}</.table_cell>
            <.table_cell class="text-end tabular-nums">{call.minutes}</.table_cell>
          </.table_row>
        </.table_body>
      </.table>
    </div>
    """
  end

  @impl true
  def mount(socket) do
    {:ok,
     socket
     |> assign(tick: 0, next: 3)
     |> stream_configure(:calls, dom_id: &"call-#{&1.id}")
     |> stream(:calls, [%{id: 1, minutes: 4}, %{id: 2, minutes: 7}])}
  end

  @impl true
  def handle_event("add", _params, socket) do
    n = socket.assigns.next

    {:noreply,
     socket
     |> assign(:next, n + 1)
     |> stream_insert(:calls, %{id: n, minutes: rem(n * 3, 11) + 1})}
  end
end
