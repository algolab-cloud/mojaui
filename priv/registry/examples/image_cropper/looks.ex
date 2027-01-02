defmodule MojaUI.Examples.ImageCropper.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ImageCropper

  def title, do: dgettext("examples", "Tools, lines and height")

  def description,
    do:
      dgettext(
        "examples",
        "`tools` says which tools there are, `guides` when the lines show, and `stage_class` how high it is."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-3xl gap-8 md:grid-cols-2">
      <.image_cropper
        id={"#{@id}-lines"}
        label={dgettext("examples", "With lines")}
        src="/images/photo.webp"
        aspect="4:5"
        guides="always"
        tools={~w(zoom)}
      />
      <.image_cropper
        id={"#{@id}-bare"}
        label={dgettext("examples", "Without tools")}
        src="/images/photo.webp"
        aspect="21:9"
        tools={[]}
        stage_class="h-48 rounded-none"
      />
    </div>
    """
  end
end
