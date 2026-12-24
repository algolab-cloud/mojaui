defmodule MojaUI.Examples.AudioPlayer.List do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AudioPlayer

  def title, do: dgettext("examples", "Compact rows in a list")

  def description,
    do:
      dgettext(
        "examples",
        "Compact rows for a list of recordings: starting one stops the others."
      )

  def mount(socket), do: {:ok, assign(socket, :src, tune(6))}

  # A short run of soft notes, made here so the example needs no sound file.
  defp tune(seconds) do
    rate = 8000

    samples =
      for n <- 0..(rate * seconds - 1), into: <<>> do
        note = Enum.at([392, 440, 523, 440], rem(div(n, div(rate, 2)), 4))
        fade = 1 - rem(n, div(rate, 2)) / div(rate, 2)
        <<round(128 + 40 * fade * :math.sin(2 * :math.pi() * note * n / rate))>>
      end

    header =
      <<"RIFF", byte_size(samples) + 36::little-32, "WAVEfmt ", 16::little-32, 1::little-16,
        1::little-16, rate::little-32, rate::little-32, 1::little-16, 8::little-16, "data",
        byte_size(samples)::little-32>>

    "data:audio/wav;base64," <> Base.encode64(header <> samples)
  end

  def render(assigns) do
    ~H"""
    <ul id={@id} class="flex w-full max-w-xl flex-col divide-y p-6">
      <li :for={n <- 1..3} class="py-2">
        <.audio_player
          id={"#{@id}-#{n}"}
          src={@src}
          label={dgettext("examples", "Message %{n}", n: n)}
          duration={6}
          compact
        />
      </li>
    </ul>
    """
  end
end
