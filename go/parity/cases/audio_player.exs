defmodule Parity.Cases.AudioPlayer do
  use Parity.Cases
  import MojaUI.Components.AudioPlayer

  def cases do
    assigns = %{}

    [
      {"waiting", ~H|<.audio_player id="a" label="Greeting" />|},
      {"with src and duration",
       ~H|<.audio_player id="a" src="/clip.wav" label="Voice note" duration={125} />|},
      {"long duration",
       ~H|<.audio_player id="a" src="/talk.mp3" label="Talk" duration={3665} preload="none" />|},
      {"compact",
       ~H|<.audio_player id="a" src="/clip.wav" label="Note" duration={30} compact />|},
      {"download filename",
       ~H|<.audio_player id="a" src="/clip.wav" label="Note" download="note.wav" preload="auto" />|},
      {"no download", ~H|<.audio_player id="a" src="/clip.wav" label="Note" download={false} />|},
      {"loading", ~H|<.audio_player id="a" src="/clip.wav" label="Note" loading />|},
      {"error with retry",
       ~H|<.audio_player id="a" label="Note" error="Could not fetch" on_retry="retry" />|},
      {"error without retry", ~H|<.audio_player id="a" label="Note" error="Could not fetch" />|},
      {"disabled",
       ~H|<.audio_player id="a" src="/clip.wav" label="Note" duration={10} disabled class="mt-2" />|}
    ]
  end
end
