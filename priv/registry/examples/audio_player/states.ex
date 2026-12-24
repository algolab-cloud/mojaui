defmodule MojaUI.Examples.AudioPlayer.States do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AudioPlayer

  def title, do: dgettext("examples", "Loading, errors and no download")

  def description,
    do:
      dgettext("examples", "While the address is fetched, when it fails, and without a download.")

  def mount(socket), do: {:ok, assign(socket, :asked, 0)}

  def handle_event("retry", _params, socket),
    do: {:noreply, update(socket, :asked, &(&1 + 1))}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-xl flex-col gap-6 p-6">
      <.audio_player
        id={"#{@id}-loading"}
        label={dgettext("examples", "Greeting")}
        loading
        download={false}
      />
      <.audio_player
        id={"#{@id}-server"}
        label={dgettext("examples", "Waiting music")}
        error={dgettext("examples", "The recording is not ready yet")}
        on_retry="retry"
        target={@myself}
        download={false}
      />
      <p class="sr-only" data-testid="asked">{@asked}</p>
      <.audio_player
        id={"#{@id}-broken"}
        src="/missing-recording.wav"
        label={dgettext("examples", "Old message")}
        download={false}
      />
    </div>
    """
  end
end
