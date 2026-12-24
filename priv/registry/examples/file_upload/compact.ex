defmodule MojaUI.Examples.FileUpload.Compact do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FileUpload

  def title, do: dgettext("examples", "A compact form")

  def description,
    do: dgettext("examples", "A small version for a row in a form.")

  def mount(socket) do
    {:ok,
     allow_upload(socket, :files,
       accept: :any,
       max_entries: 4,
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
        compact
        label={dgettext("examples", "Attach")}
      />
    </form>
    """
  end
end
