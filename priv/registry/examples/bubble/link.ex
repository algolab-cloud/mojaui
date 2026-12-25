defmodule MojaUI.Examples.Bubble.Link do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble

  def title, do: dgettext("examples", "Link and button")

  def description,
    do: dgettext("examples", "A bubble as a link or a button, for quick replies.")

  def mount(socket) do
    {:ok, assign(socket, picked: nil)}
  end

  def handle_event("pick", %{"reply" => reply}, socket) do
    {:noreply, assign(socket, picked: reply)}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col gap-8 p-6">
      <.bubble variant="muted">
        <.bubble_content>
          {dgettext("examples", "Where should we meet?")}
        </.bubble_content>
      </.bubble>
      <.bubble variant="outline" align="end">
        <.bubble_content type="button" phx-click="pick" phx-value-reply="office" phx-target={@myself}>
          {dgettext("examples", "The office")}
        </.bubble_content>
      </.bubble>
      <.bubble variant="outline" align="end">
        <.bubble_content type="button" phx-click="pick" phx-value-reply="online" phx-target={@myself}>
          {dgettext("examples", "A call")}
        </.bubble_content>
      </.bubble>
      <.bubble variant="outline" align="end">
        <.bubble_content href="#">
          {dgettext("examples", "The shared document")}
        </.bubble_content>
      </.bubble>
      <p :if={@picked} id="bubble-picked" class="text-xs text-muted-foreground">
        {dgettext("examples", "Picked: %{reply}", reply: @picked)}
      </p>
    </div>
    """
  end
end
