defmodule MojaUI.Examples.FileUpload.Animated do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FileUpload

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Files that move in")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "A chosen file rises into the list, and the icon lifts while a file is held over the area."
      )

  @impl true
  def mount(socket) do
    {:ok,
     allow_upload(socket, :files,
       accept: ~w(.png .jpg .jpeg .pdf .txt),
       max_entries: 3,
       max_file_size: 2_000_000,
       auto_upload: true
     )}
  end

  @impl true
  def handle_event("validate", _params, socket), do: {:noreply, socket}

  def handle_event("cancel", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :files, ref)}

  @impl true
  def render(assigns) do
    ~H"""
    <form id={"#{@id}-form"} class="w-full max-w-md p-6" phx-change="validate" phx-target={@myself}>
      <.file_upload
        id={"#{@id}-files"}
        upload={@uploads.files}
        on_cancel="cancel"
        target={@myself}
        icon="image"
        animate
      />
    </form>
    """
  end
end
