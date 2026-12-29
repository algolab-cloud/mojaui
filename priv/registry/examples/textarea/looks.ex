defmodule MojaUI.Examples.Textarea.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Textarea

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Looks")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The looks of an input, a counter, and what a person can drag.")

  @impl true
  def update(assigns, socket) do
    {:ok, socket |> assign(assigns) |> assign_new(:note, fn -> "" end)}
  end

  @impl true
  def handle_event("type", params, socket) do
    {:noreply, assign(socket, :note, params["note"] || socket.assigns.note)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <form
      id={@id}
      class="grid w-full max-w-sm gap-6"
      phx-change="type"
      phx-target={@myself}
      phx-submit="type"
    >
      <div class="grid gap-2">
        <.label for={"#{@id}-filled"}>{dgettext("examples", "Filled")}</.label>
        <.textarea
          id={"#{@id}-filled"}
          name="note"
          value={@note}
          variant="filled"
          resize="none"
          maxlength="80"
          counter
          class="max-h-40"
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-underline"}>{dgettext("examples", "Underline")}</.label>
        <.textarea
          id={"#{@id}-underline"}
          name="more"
          size="sm"
          variant="underline"
          resize="vertical"
          placeholder={dgettext("examples", "Write a note.")}
        />
      </div>
    </form>
    """
  end
end
