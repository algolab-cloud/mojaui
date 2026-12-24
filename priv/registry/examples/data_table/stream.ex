defmodule MojaUI.Examples.DataTable.Stream do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.DataTable

  def title, do: dgettext("examples", "Rows from a stream")

  def description,
    do: dgettext("examples", "Rows from a LiveView stream.")

  # Calls come in one at a time, so they are a stream. The table does not sort,
  # select or page them: it has no `query`. `row_click` gives the name a button,
  # and `row_attrs` marks the row that is open. A stream row is drawn when it is
  # inserted, so opening a call inserts that row again, and the one that was open.
  def mount(socket) do
    calls = [
      %{id: 1, from: "Amina", missed: false},
      %{id: 2, from: "Baraka", missed: true}
    ]

    {:ok, socket |> assign(tick: 0, next: 3, open: nil, calls: calls) |> stream(:calls, calls)}
  end

  def handle_event("add", _params, socket) do
    id = socket.assigns.next
    call = %{id: id, from: Enum.at(~w(Chausiku Daudi Eshe), rem(id, 3)), missed: rem(id, 2) == 0}
    socket = assign(socket, next: id + 1, calls: [call | socket.assigns.calls])
    {:noreply, stream_insert(socket, :calls, call, at: 0)}
  end

  def handle_event("clear", _params, socket),
    do: {:noreply, socket |> assign(open: nil, calls: []) |> stream(:calls, [], reset: true)}

  def handle_event("open", %{"id" => id}, socket) do
    %{calls: calls, open: was} = socket.assigns

    socket =
      for call <- calls, call.id in [id, was], reduce: assign(socket, :open, id) do
        socket -> stream_insert(socket, :calls, call)
      end

    {:noreply, socket}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col gap-4 p-6">
      <div class="flex flex-wrap gap-2">
        <.button id="add-call" size="sm" phx-click="add" phx-target={@myself}>
          {dgettext("examples", "Add a call")}
        </.button>
        <.button id="clear-calls" size="sm" variant="outline" phx-click="clear" phx-target={@myself}>
          {dgettext("examples", "Clear")}
        </.button>
      </div>
      <.data_table
        id="live-calls"
        label={dgettext("examples", "Calls")}
        rows={@streams.calls}
        row_click={&JS.push("open", value: %{id: &1.id}, target: @myself)}
        row_attrs={&%{class: &1.id == @open && "bg-muted"}}
      >
        <:col :let={c} label={dgettext("examples", "Caller")} class="font-medium">{c.from}</:col>
        <:col :let={c} label={dgettext("examples", "Status")}>
          <.badge variant={if c.missed, do: "outline", else: "secondary"}>
            {if c.missed,
              do: dgettext("examples", "Missed call"),
              else: dgettext("examples", "Answered call")}
          </.badge>
        </:col>
        <:empty
          icon="phone"
          title={dgettext("examples", "No calls yet")}
          description={dgettext("examples", "Calls to your number will show up here.")}
        />
      </.data_table>
      <p :if={@open} id="opened" role="status" class="text-sm text-muted-foreground">
        {dgettext("examples", "Opened the call from %{name}", name: open_name(@calls, @open))}
      </p>
    </div>
    """
  end

  defp open_name(calls, id), do: Enum.find(calls, &(&1.id == id)).from
end
