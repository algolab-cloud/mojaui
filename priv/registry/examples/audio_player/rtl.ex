defmodule MojaUI.Examples.AudioPlayer.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AudioPlayer

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The controls follow the page direction.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, src: tune())}

  # Four seconds of a soft note, made here so the example needs no sound file.
  defp tune do
    samples = for n <- 0..31_999, into: <<>>, do: <<round(128 + 30 * :math.sin(n / 3))>>

    header =
      <<"RIFF", byte_size(samples) + 36::little-32, "WAVEfmt ", 16::little-32, 1::little-16,
        1::little-16, 8000::little-32, 8000::little-32, 1::little-16, 8::little-16, "data",
        byte_size(samples)::little-32>>

    "data:audio/wav;base64," <> Base.encode64(header <> samples)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-xl p-6">
      <.audio_player id="audio-rtl" src={@src} label={dgettext("examples", "Greeting")} duration={4} />
    </div>
    """
  end
end
