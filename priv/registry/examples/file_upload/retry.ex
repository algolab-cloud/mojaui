defmodule MojaUI.Examples.FileUpload.Retry.Writer do
  @moduledoc false
  # Takes a while over each piece, and loses the connection on every first try.
  @behaviour Phoenix.LiveView.UploadWriter

  def init(tries), do: {:ok, %{try: :atomics.add_get(tries, 1, 1), pieces: 0}}

  def meta(state), do: state

  def write_chunk(_data, state) do
    Process.sleep(150)

    if rem(state.try, 2) == 1 and state.pieces == 3,
      do: {:error, :connection_lost, state},
      else: {:ok, %{state | pieces: state.pieces + 1}}
  end

  def close(state, _reason), do: {:ok, state}
end

defmodule MojaUI.Examples.FileUpload.Retry do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FileUpload

  alias MojaUI.Examples.FileUpload.Retry.Writer

  def title, do: dgettext("examples", "A slow upload that fails once")

  def description,
    do: dgettext("examples", "A slow upload that fails once and can be tried again.")

  def mount(socket) do
    tries = :atomics.new(1, [])

    {:ok,
     allow_upload(socket, :files,
       accept: :any,
       max_entries: 1,
       max_file_size: 2_000_000,
       chunk_size: 16_000,
       auto_upload: true,
       writer: fn _name, _entry, _socket -> {Writer, tries} end
     )}
  end

  def handle_event("validate", _params, socket), do: {:noreply, socket}

  def handle_event("cancel", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :files, ref)}

  def render(assigns) do
    ~H"""
    <form id={"#{@id}-form"} class="w-full max-w-md p-6" phx-change="validate" phx-target={@myself}>
      <.file_upload id={"#{@id}-files"} upload={@uploads.files} on_cancel="cancel" target={@myself} />
    </form>
    """
  end
end
