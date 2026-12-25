defmodule MojaUI.Examples.Attachment.Upload do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Attachment
  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Spinner

  @max_size 200_000

  def title, do: dgettext("examples", "A LiveView upload")

  def description,
    do: dgettext("examples", "A real LiveView upload: choose files and watch the progress.")

  def mount(socket) do
    {:ok,
     socket
     |> allow_upload(:files,
       accept: ~w(.png .jpg .jpeg .txt .pdf),
       max_entries: 3,
       max_file_size: @max_size,
       auto_upload: true
     )}
  end

  def handle_event("validate", _params, socket), do: {:noreply, socket}

  def handle_event("cancel", %{"ref" => ref}, socket),
    do: {:noreply, cancel_upload(socket, :files, ref)}

  defp describe(upload, entry) do
    case upload_errors(upload, entry) do
      [error | _] -> error_text(error)
      [] when entry.done? -> size(entry.client_size)
      [] -> "#{entry.progress}%"
    end
  end

  defp error_text(:too_large), do: dgettext("examples", "The file is larger than 200 KB")
  defp error_text(:not_accepted), do: dgettext("examples", "This kind of file is not allowed")
  defp error_text(:too_many_files), do: dgettext("examples", "Too many files")
  defp error_text(_), do: dgettext("examples", "The file could not be uploaded")

  defp state(upload, entry) do
    cond do
      upload_errors(upload, entry) != [] -> "error"
      entry.done? -> "done"
      true -> "uploading"
    end
  end

  defp size(bytes) when bytes < 1000, do: "#{bytes} B"
  defp size(bytes), do: "#{Float.round(bytes / 1000, 1)} KB"

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-4 p-6">
      <form id={"#{@id}-form"} phx-change="validate" phx-target={@myself} class="flex flex-col gap-3">
        <.live_file_input upload={@uploads.files} class="peer sr-only" />
        <label
          for={@uploads.files.ref}
          class={[
            button_variants(variant: "outline"),
            "peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-ring"
          ]}
          data-testid="pick-file"
        >
          <.icon name="plus" />
          {dgettext("examples", "Choose files")}
        </label>
        <p class="text-xs text-muted-foreground">
          {dgettext("examples", "Images, text or PDF, up to 200 KB each.")}
        </p>
      </form>

      <p
        :for={error <- upload_errors(@uploads.files)}
        class="text-sm text-destructive"
        role="alert"
        data-testid="upload-error"
      >
        {error_text(error)}
      </p>

      <div id={"#{@id}-list"} class="flex flex-col items-start gap-3">
        <.attachment
          :for={entry <- @uploads.files.entries}
          id={"#{@id}-#{entry.ref}"}
          state={state(@uploads.files, entry)}
        >
          <.attachment_media>
            <.spinner :if={state(@uploads.files, entry) == "uploading"} />
            <.icon :if={state(@uploads.files, entry) == "error"} name="circle-alert" />
            <.icon :if={state(@uploads.files, entry) == "done"} name="scroll-text" />
          </.attachment_media>
          <.attachment_content>
            <.attachment_title>{entry.client_name}</.attachment_title>
            <.attachment_description role={state(@uploads.files, entry) == "error" && "alert"}>
              {describe(@uploads.files, entry)}
            </.attachment_description>
          </.attachment_content>
          <.attachment_actions>
            <.attachment_action
              label={dgettext("examples", "Remove %{name}", name: entry.client_name)}
              phx-click="cancel"
              phx-value-ref={entry.ref}
              phx-target={@myself}
            >
              <.icon name="x" />
            </.attachment_action>
          </.attachment_actions>
        </.attachment>
      </div>
    </div>
    """
  end
end
