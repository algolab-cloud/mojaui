defmodule MojaUI.Examples.PromptInput.Files do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Attachment
  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.PromptInput

  def title, do: dgettext("examples", "With files")

  def description,
    do:
      dgettext(
        "examples",
        "A real LiveView upload: choose files or drop them on the field. They can be sent without a text."
      )

  @impl true
  def mount(socket) do
    {:ok,
     socket
     |> assign(sent: nil)
     |> allow_upload(:files,
       accept: ~w(.png .jpg .jpeg .txt .pdf),
       max_entries: 3,
       max_file_size: 200_000,
       auto_upload: true
     )}
  end

  @impl true
  def handle_event("change", _params, socket), do: {:noreply, socket}

  def handle_event("remove", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :files, ref)}

  def handle_event("ask", _params, socket) do
    # Keep the files where your app keeps them; the example drops them.
    names =
      consume_uploaded_entries(socket, :files, fn _file, entry -> {:ok, entry.client_name} end)

    sent =
      if names == [],
        do: dgettext("examples", "Sent without files."),
        else: dgettext("examples", "Sent with %{files}.", files: Enum.join(names, ", "))

    {:noreply, assign(socket, sent: sent)}
  end

  defp note(upload, entry) do
    case upload_errors(upload, entry) do
      [] when entry.done? -> dgettext("examples", "Ready")
      [] -> "#{entry.progress}%"
      [:too_large | _] -> dgettext("examples", "The file is larger than 200 KB")
      _ -> dgettext("examples", "This kind of file is not allowed")
    end
  end

  defp state(upload, entry) do
    cond do
      upload_errors(upload, entry) != [] -> "error"
      entry.done? -> "done"
      true -> "uploading"
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-lg gap-3">
      <.prompt_input
        id={"#{@id}-ask"}
        on_submit="ask"
        on_change="change"
        target={@myself}
        allow_empty={@uploads.files.entries != []}
        phx-drop-target={@uploads.files.ref}
      >
        <:header :if={@uploads.files.entries != []}>
          <.attachment
            :for={entry <- @uploads.files.entries}
            id={"#{@id}-file-#{entry.ref}"}
            size="xs"
            state={state(@uploads.files, entry)}
          >
            <.attachment_media><.icon name="file-text" /></.attachment_media>
            <.attachment_content>
              <.attachment_title>{entry.client_name}</.attachment_title>
              <.attachment_description>{note(@uploads.files, entry)}</.attachment_description>
            </.attachment_content>
            <.attachment_actions>
              <.attachment_action
                label={dgettext("examples", "Remove %{name}", name: entry.client_name)}
                phx-click="remove"
                phx-value-ref={entry.ref}
                phx-target={@myself}
              >
                <.icon name="x" />
              </.attachment_action>
            </.attachment_actions>
          </.attachment>
        </:header>
        <:tools>
          <.live_file_input upload={@uploads.files} class="peer sr-only" />
          <label
            for={@uploads.files.ref}
            class={
              cn([
                button_variants(variant: "ghost", size: "icon-sm"),
                "cursor-pointer peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-ring"
              ])
            }
          >
            <.icon name="paperclip" />
            <span class="sr-only">{dgettext("examples", "Add files")}</span>
          </label>
        </:tools>
      </.prompt_input>
      <p role="status" class="min-h-5 text-sm wrap-break-word text-muted-foreground">
        {if upload_errors(@uploads.files) == [],
          do: @sent,
          else: dgettext("examples", "Three files at most.")}
      </p>
    </div>
    """
  end
end
