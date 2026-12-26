defmodule MojaUIDocs.Test.NeedsAServer do
  @moduledoc "A live component that reads a file: the static export has to stop at it."
  use Phoenix.LiveComponent

  @impl true
  def handle_event("read", %{"name" => name}, socket) do
    {:ok, text} = File.read(name)
    {:noreply, assign(socket, :text, text)}
  end

  @impl true
  def render(assigns), do: ~H"<p>{@text}</p>"
end
