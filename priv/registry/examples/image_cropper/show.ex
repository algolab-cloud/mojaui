defmodule MojaUI.Examples.ImageCropper.Show do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ImageCropper

  def title, do: dgettext("examples", "Shown again")

  def description,
    do:
      dgettext(
        "examples",
        "`cropped_image` shows a part of one picture, from its numbers. There is no second file."
      )

  defp parts do
    size = %{source_width: 1600, source_height: 1067}

    [
      {dgettext("examples", "A round part"), %{x: 640, y: 240, width: 420, height: 420},
       "rounded-full"},
      {dgettext("examples", "A wide part"), %{x: 0, y: 560, width: 1200, height: 500},
       "rounded-lg"},
      {dgettext("examples", "Flipped and tilted"),
       %{x: 520, y: 420, width: 700, height: 560, rotate: 8, flip: true}, "rounded-lg"}
    ]
    |> Enum.map(fn {label, crop, class} -> {label, Map.merge(crop, size), class} end)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-2xl items-center gap-6 sm:grid-cols-3">
      <.cropped_image
        :for={{label, crop, class} <- parts()}
        src="/images/photo.webp"
        crop={crop}
        alt={label}
        class={class}
      />
    </div>
    """
  end
end
