defmodule MojaUI.Examples.FileUpload.Several do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FileUpload

  def title, do: dgettext("examples", "Several files, with picture previews")

  def description,
    do: dgettext("examples", "Several files with picture previews.")

  def mount(socket) do
    {:ok,
     allow_upload(socket, :files,
       accept: ~w(.png .jpg .jpeg .pdf .txt),
       max_entries: 3,
       max_file_size: 2_000_000,
       auto_upload: true
     )}
  end

  def handle_event("validate", _params, socket), do: {:noreply, socket}

  def handle_event("cancel", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :files, ref)}

  def render(assigns) do
    ~H"""
    <form id={"#{@id}-form"} class="w-full max-w-md p-6" phx-change="validate" phx-target={@myself}>
      <.file_upload
        id={"#{@id}-files"}
        upload={@uploads.files}
        on_cancel="cancel"
        target={@myself}
        description={dgettext("examples", "Pictures, PDF or text. Up to 3 files of 2 MB.")}
      />
    </form>
    """
  end
end
