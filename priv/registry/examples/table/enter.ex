defmodule MojaUI.Examples.Table.Enter do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Table
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "A row that comes in")

  def description,
    do:
      dgettext(
        "examples",
        "Only a row that is added while you look comes in. The first ones are simply there."
      )

  @impl true
  def mount(socket) do
    {:ok,
     socket
     |> assign(:next, 3)
     |> stream_configure(:calls, dom_id: &"enter-call-#{&1.id}")
     |> stream(:calls, [%{id: 2, minutes: 7, new: false}, %{id: 1, minutes: 4, new: false}])}
  end

  @impl true
  def handle_event("add", _params, socket) do
    n = socket.assigns.next
    call = %{id: n, minutes: rem(n * 3, 11) + 1, new: true}
    {:noreply, socket |> assign(:next, n + 1) |> stream_insert(:calls, call, at: 0)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-3">
      <.button
        id={"#{@id}-add"}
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
          <.table_row :for={{dom_id, call} <- @streams.calls} id={dom_id} enter={call.new}>
            <.table_cell>{dgettext("examples", "Call %{n}", n: call.id)}</.table_cell>
            <.table_cell class="text-end tabular-nums">{call.minutes}</.table_cell>
          </.table_row>
        </.table_body>
      </.table>
    </div>
    """
  end
end
