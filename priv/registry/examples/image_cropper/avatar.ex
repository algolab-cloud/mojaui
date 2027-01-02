defmodule MojaUI.Examples.ImageCropper.Avatar do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ImageCropper

  def title, do: dgettext("examples", "A round picture")

  def description,
    do:
      dgettext(
        "examples",
        "Drag the picture, bring it nearer, straighten or turn it. Only the part in the frame is uploaded."
      )

  def mount(socket) do
    {:ok,
     allow_upload(socket, :photo,
       accept: ~w(.jpg .jpeg .png),
       max_entries: 1,
       auto_upload: true,
       progress: &stored/3
     )}
  end

  def handle_event("change", _params, socket), do: {:noreply, socket}

  # An app copies the file to its storage here. This page keeps none.
  defp stored(:photo, entry, socket) do
    if entry.done?, do: consume_uploaded_entry(socket, entry, fn _file -> {:ok, nil} end)
    {:noreply, socket}
  end

  def render(assigns) do
    ~H"""
    <form id={@id} phx-change="change" phx-target={@myself} class="w-full max-w-lg">
      <.image_cropper
        id={"#{@id}-photo"}
        label={dgettext("examples", "Your photo")}
        upload={@uploads.photo}
        src="/images/photo.webp"
        aspect="1:1"
        shape="circle"
        width={512}
      />
    </form>
    """
  end
end
