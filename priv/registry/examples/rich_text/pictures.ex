defmodule MojaUI.Examples.RichText.Pictures do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RichText

  # The site keeps no file of a visitor: this one stands in its place.
  @sample "/images/blocks/dashboard_simple-light.webp"

  def title, do: dgettext("examples", "Pictures")

  def description,
    do:
      dgettext(
        "examples",
        "Choose a picture, paste it or drop it in. This page keeps no files, so it shows a sample in place of yours."
      )

  def mount(socket) do
    {:ok,
     allow_upload(socket, :pictures,
       accept: ~w(.png .jpg .jpeg .webp),
       max_file_size: 5_000_000,
       auto_upload: true,
       progress: &stored/3
     )}
  end

  def handle_event("change", _params, socket), do: {:noreply, socket}

  defp stored(:pictures, entry, socket) do
    if entry.done? do
      # An app copies the file to its storage here, and gives the address of the copy.
      url = consume_uploaded_entry(socket, entry, fn _file -> {:ok, @sample} end)

      {:noreply,
       MojaUI.RichText.put_image(socket, "#{socket.assigns.id}-report", url, entry.client_name)}
    else
      {:noreply, socket}
    end
  end

  def render(assigns) do
    ~H"""
    <form id={@id} phx-change="change" phx-target={@myself} class="w-full max-w-lg">
      <.rich_text
        id={"#{@id}-report"}
        name="report"
        label={dgettext("examples", "Report")}
        placeholder={dgettext("examples", "Write the report, and drop a picture in…")}
        tools={~w(bold italic | bullets image)}
        upload={@uploads.pictures}
        variant="filled"
        content_class="min-h-40"
      />
    </form>
    """
  end
end
