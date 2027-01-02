## Usage

```heex
<form id="profile" phx-change="validate" phx-submit="save">
  <.image_cropper
    id="photo"
    label="Your photo"
    upload={@uploads.photo}
    aspect="1:1"
    shape="circle"
    width={512}
  />
</form>
```

The browser cuts the picture and uploads only that part, as any LiveView upload:

```elixir
def mount(_params, _session, socket) do
  {:ok,
   allow_upload(socket, :photo,
     accept: ~w(.jpg .jpeg .png),
     max_entries: 1,
     auto_upload: true
   )}
end

def handle_event("validate", _params, socket), do: {:noreply, socket}

def handle_event("save", _params, socket) do
  consume_uploaded_entries(socket, :photo, fn %{path: path}, _entry ->
    {:ok, File.cp!(path, "priv/static/uploads/photo.jpg")}
  end)

  {:noreply, socket}
end
```

To begin with a picture that you have, give its address as `src` too.

## Only the numbers

Without `upload` nothing is sent but where the frame is. Keep the whole picture, and show the part or cut it on the server:

```heex
<.image_cropper
  id="cover"
  label="Cover"
  src={@photo.url}
  name="crop"
  value={@photo.crop}
  aspect="16:9"
/>

<.cropped_image src={@photo.url} crop={@photo.crop} alt="Cover" />
```

```elixir
def handle_event("save", %{"crop" => crop}, socket) do
  case MojaUI.Components.ImageCropper.read(crop) do
    {:ok, crop} -> {:noreply, assign(socket, :crop, crop)}
    :error -> {:noreply, socket}
  end
end
```
