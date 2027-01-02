defmodule MojaUI.Examples.ImageCropper.Dialog do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Dialog
  import MojaUI.Components.ImageCropper

  @photo "/images/photo.webp"
  @crop %{x: 640, y: 240, width: 420, height: 420, source_width: 1600, source_height: 1067}

  def title, do: dgettext("examples", "In a dialog")

  def description,
    do:
      dgettext(
        "examples",
        "The whole picture is kept, with the part that shows. Save writes the numbers."
      )

  def mount(socket), do: {:ok, assign(socket, crop: @crop, photo: @photo, open: false)}

  def handle_event("open", %{"open" => open}, socket),
    do: {:noreply, assign(socket, :open, open)}

  def handle_event("save", %{"crop" => crop}, socket) do
    case read(crop) do
      {:ok, crop} -> {:noreply, assign(socket, crop: crop, open: false)}
      :error -> {:noreply, socket}
    end
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-4">
      <.cropped_image
        src={@photo}
        crop={@crop}
        alt={dgettext("examples", "Your photo")}
        class="size-20 rounded-full"
      />
      <.dialog id={"#{@id}-dialog"} open={@open} on_open_change="open" target={@myself}>
        <.dialog_trigger for={"#{@id}-dialog"} variant="outline">
          {dgettext("examples", "Edit photo")}
        </.dialog_trigger>
        <.dialog_content for={"#{@id}-dialog"} class="sm:max-w-lg">
          <form id={"#{@id}-form"} phx-submit="save" phx-target={@myself} class="grid gap-4">
            <.dialog_header>
              <.dialog_title for={"#{@id}-dialog"}>
                {dgettext("examples", "Edit photo")}
              </.dialog_title>
            </.dialog_header>
            <.image_cropper
              id={"#{@id}-crop"}
              label={dgettext("examples", "Your photo")}
              src={@photo}
              name="crop"
              value={@crop}
              aspect="1:1"
              shape="circle"
            />
            <.dialog_footer>
              <.button type="submit">{dgettext("examples", "Save")}</.button>
            </.dialog_footer>
          </form>
        </.dialog_content>
      </.dialog>
    </div>
    """
  end
end
