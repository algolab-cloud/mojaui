defmodule ContainersWeb.OtherLive do
  @moduledoc "A second LiveView, for live navigation away from the lab and back."
  use ContainersWeb, :live_view

  @impl true
  def render(assigns) do
    ~H"""
    <main class="mx-auto max-w-3xl space-y-4 p-6">
      <h1 id="other-title" class="text-xl font-semibold">Another page</h1>
      <.link id="link-back" navigate={~p"/"} class="btn btn-sm">Back to the lab</.link>
    </main>
    """
  end
end
