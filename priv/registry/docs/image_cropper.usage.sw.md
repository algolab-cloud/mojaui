## Matumizi

```heex
<form id="profile" phx-change="validate" phx-submit="save">
  <.image_cropper
    id="photo"
    label="Picha yako"
    upload={@uploads.photo}
    aspect="1:1"
    shape="circle"
    width={512}
  />
</form>
```

Kivinjari kinakata picha na kupakia sehemu hiyo tu, kama upakiaji wowote wa LiveView:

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

Kuanza na picha uliyonayo, toa pia anwani yake kwa `src`.

## Namba tu

Bila `upload` kinachotumwa ni mahali fremu ilipo tu. Tunza picha yote, na uonyeshe sehemu hiyo au uikate kwenye seva:

```heex
<.image_cropper
  id="cover"
  label="Jalada"
  src={@photo.url}
  name="crop"
  value={@photo.crop}
  aspect="16:9"
/>

<.cropped_image src={@photo.url} crop={@photo.crop} alt="Jalada" />
```

```elixir
def handle_event("save", %{"crop" => crop}, socket) do
  case MojaUI.Components.ImageCropper.read(crop) do
    {:ok, crop} -> {:noreply, assign(socket, :crop, crop)}
    :error -> {:noreply, socket}
  end
end
```
