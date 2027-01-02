defmodule MojaUI.Examples.ImageCropper.Numbers do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ImageCropper

  @photo "/images/photo.webp"

  def title, do: dgettext("examples", "Only the numbers")

  def description,
    do:
      dgettext(
        "examples",
        "Nothing is uploaded. The form gets where the frame is, and the server shows that part."
      )

  def mount(socket), do: {:ok, assign(socket, crop: nil, photo: @photo)}

  def handle_event("change", %{"cover" => cover}, socket) do
    case read(cover) do
      {:ok, crop} -> {:noreply, assign(socket, :crop, crop)}
      :error -> {:noreply, socket}
    end
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-3xl items-start gap-6 md:grid-cols-[2fr_1fr]">
      <form id={"#{@id}-form"} phx-change="change" phx-target={@myself}>
        <.image_cropper
          id={"#{@id}-cover"}
          label={dgettext("examples", "Cover")}
          src={@photo}
          name="cover"
          aspect="16:9"
          aspects={~w(16:9 1:1 free)}
        />
      </form>
      <div class="grid gap-3">
        <.cropped_image
          src={@photo}
          crop={@crop}
          alt={dgettext("examples", "The part you chose")}
          class="rounded-lg border"
        />
        <dl
          :if={@crop}
          class="grid grid-cols-[auto_1fr] gap-x-4 gap-y-1 text-sm text-muted-foreground tabular-nums"
        >
          <dt>{"x, y"}</dt>
          <dd>{@crop.x}, {@crop.y}</dd>
          <dt>{dgettext("examples", "Size")}</dt>
          <dd>{@crop.width} × {@crop.height}</dd>
          <dt>{dgettext("examples", "Turned")}</dt>
          <dd>{@crop.rotate}°</dd>
        </dl>
      </div>
    </div>
    """
  end
end
