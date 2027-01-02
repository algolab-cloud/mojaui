defmodule MojaUI.Examples.ImageCropper.Free do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ImageCropper

  def title, do: dgettext("examples", "Any shape")

  def description,
    do:
      dgettext(
        "examples",
        "Choose a picture of your own. The sides and corners of the frame can be dragged, or pick a shape. It stays on this page."
      )

  def mount(socket),
    do: {:ok, allow_upload(socket, :cover, accept: ~w(.jpg .jpeg .png .webp), max_entries: 1)}

  def handle_event("change", _params, socket), do: {:noreply, socket}

  def render(assigns) do
    ~H"""
    <form id={@id} phx-change="change" phx-target={@myself} class="w-full max-w-lg">
      <.image_cropper
        id={"#{@id}-cover"}
        label={dgettext("examples", "Cover")}
        upload={@uploads.cover}
        name="part"
        aspects={~w(free original 1:1 4:5 16:9)}
        min_width={200}
        min_height={200}
        hint={dgettext("examples", "At least 200 by 200 pixels")}
      />
    </form>
    """
  end
end
