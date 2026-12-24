defmodule MojaUI.Examples.Bubble.Reactions do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble

  def title, do: dgettext("examples", "Reactions")

  def description,
    do: dgettext("examples", "Emoji or buttons pinned to a corner of the bubble.")

  def mount(socket) do
    {:ok, assign(socket, liked: false)}
  end

  def handle_event("like", _params, socket) do
    {:noreply, update(socket, :liked, &(!&1))}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col gap-8 p-6">
      <.bubble variant="muted">
        <.bubble_content>
          {dgettext("examples", "The draft is ready for review.")}
        </.bubble_content>
        <.bubble_reactions>👍 ❤️ 🎉</.bubble_reactions>
      </.bubble>
      <.bubble variant="muted">
        <.bubble_content>
          {dgettext("examples", "Can we move the call to Thursday?")}
        </.bubble_content>
        <.bubble_reactions side="top" align="start">
          <button
            type="button"
            phx-click="like"
            phx-target={@myself}
            aria-label={dgettext("examples", "Thumbs up")}
            aria-pressed={@liked}
            class="rounded-full px-1.5 py-0.5 text-sm transition-colors hover:bg-accent data-[on=true]:bg-accent"
            data-on={@liked}
          >
            👍
          </button>
          <button
            type="button"
            aria-label={dgettext("examples", "Thumbs down")}
            class="rounded-full px-1.5 py-0.5 text-sm transition-colors hover:bg-accent"
          >
            👎
          </button>
        </.bubble_reactions>
      </.bubble>
      <.bubble variant="muted" align="end">
        <.bubble_content>
          {dgettext("examples", "Either day works for me.")}
        </.bubble_content>
        <.bubble_reactions>✅</.bubble_reactions>
      </.bubble>
    </div>
    """
  end
end
