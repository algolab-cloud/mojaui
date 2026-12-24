defmodule MojaUI.Examples.FileUpload.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.FileUpload
  import MojaUI.Components.Input
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "In a form, sent on submit")

  def description,
    do: dgettext("examples", "Files are sent when the form is submitted.")

  def mount(socket) do
    {:ok,
     socket
     |> assign(subject: "", errors: [], sent: nil)
     |> allow_upload(:receipts,
       accept: ~w(.png .jpg .jpeg .pdf),
       max_entries: 2,
       max_file_size: 2_000_000
     )}
  end

  def handle_event("validate", %{"subject" => subject}, socket),
    do: {:noreply, assign(socket, subject: subject, errors: [], sent: nil)}

  def handle_event("cancel", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :receipts, ref)}

  def handle_event("save", %{"subject" => subject}, socket) do
    case consume_uploaded_entries(socket, :receipts, fn _meta, entry ->
           {:ok, entry.client_name}
         end) do
      [] ->
        errors = [dgettext("examples", "Attach the receipt")]
        {:noreply, assign(socket, subject: subject, errors: errors)}

      names ->
        {:noreply, assign(socket, subject: "", errors: [], sent: length(names))}
    end
  end

  def render(assigns) do
    ~H"""
    <form
      id={"#{@id}-form"}
      class="flex w-full max-w-md flex-col gap-4 p-6"
      phx-change="validate"
      phx-submit="save"
      phx-target={@myself}
    >
      <div class="flex flex-col gap-2">
        <.label for={"#{@id}-subject"}>{dgettext("examples", "What it was for")}</.label>
        <.input type="text" id={"#{@id}-subject"} name="subject" value={@subject} />
      </div>
      <.file_upload
        id={"#{@id}-receipts"}
        upload={@uploads.receipts}
        on_cancel="cancel"
        target={@myself}
        errors={@errors}
      />
      <div class="flex items-center gap-3">
        <.button type="submit" class="max-sm:h-10">{dgettext("examples", "Send")}</.button>
        <p :if={@sent} class="text-sm text-muted-foreground" role="status">
          {dngettext("examples", "Sent with %{count} file", "Sent with %{count} files", @sent,
            count: @sent
          )}
        </p>
      </div>
    </form>
    """
  end
end
