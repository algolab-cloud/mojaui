defmodule MojaUI.Examples.Dialog.Stream do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Dialog

  def title, do: dgettext("examples", "Rows streamed in")

  def description,
    do: dgettext("examples", "A stream inside keeps updating while the dialog is open.")

  # A new row arrives with each server tick, once a second.
  def tick?, do: true

  def mount(socket) do
    {:ok, socket |> assign(tick: 0, count: 0) |> stream(:rows, [])}
  end

  def update(%{tick: tick}, socket) do
    row = %{id: tick, at: tick}

    {:ok,
     socket
     |> assign(tick: tick, count: socket.assigns.count + 1)
     |> stream_insert(:rows, row, at: 0, limit: 20)}
  end

  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.dialog id="dialog-stream">
        <.dialog_trigger for="dialog-stream" variant="outline">
          {dgettext("examples", "Show activity")}
        </.dialog_trigger>
        <.dialog_content for="dialog-stream">
          <.dialog_header>
            <.dialog_title for="dialog-stream">{dgettext("examples", "Activity")}</.dialog_title>
            <.dialog_description for="dialog-stream">
              {dgettext("examples", "New rows arrive from the server while the dialog is open.")}
            </.dialog_description>
          </.dialog_header>
          <ul
            id="dialog-stream-rows"
            tabindex="0"
            aria-labelledby="dialog-stream-title"
            phx-update="stream"
            class="grid max-h-60 gap-1 overflow-y-auto text-sm"
          >
            <li
              :for={{dom_id, row} <- @streams.rows}
              id={dom_id}
              class="rounded-md border px-3 py-2"
            >
              {dgettext("examples", "Update %{number}", number: row.at)}
            </li>
          </ul>
          <p id="dialog-stream-count" class="text-xs text-muted-foreground">
            {dgettext("examples", "Server updates: %{count}", count: @count)}
          </p>
        </.dialog_content>
      </.dialog>
    </div>
    """
  end
end
