defmodule MojaUI.Examples.FileUpload.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FileUpload

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The drop area reads from the right.")

  def mount(socket),
    do:
      {:ok,
       socket
       |> assign(:tick, 0)
       |> allow_upload(:files, accept: ~w(.jpg .png .pdf), max_entries: 3)}

  def handle_event("validate", _params, socket), do: {:noreply, socket}

  def handle_event("cancel", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :files, ref)}

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-md p-6">
      <form id="upload-rtl-form" phx-change="validate" phx-target={@myself}>
        <.file_upload id="upload-rtl" upload={@uploads.files} on_cancel="cancel" target={@myself} />
      </form>
    </div>
    """
  end
end
