defmodule MojaUI.Examples.FileType.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FileType

  @files ~w(lease.pdf letter.docx notes.txt rent.xlsx plan.pptx roof.jpg logo.svg tour.mp4
            call.mp3 photos.zip app.ex rooms.json title.woff2 guide.epub hello.eml visit.ics
            setup.apk server.pem contracts/)

  @impl true
  def title, do: dgettext("examples", "Every family")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The name of the file is enough. Its family gives the drawing and the colour."
      )

  @impl true
  def render(assigns) do
    assigns = assign(assigns, files: @files)

    ~H"""
    <ul id={@id} class="grid w-full max-w-2xl grid-cols-3 gap-x-4 gap-y-6 sm:grid-cols-5">
      <li :for={file <- @files} class="flex min-w-0 flex-col items-center gap-2 text-center">
        <.file_type name={file} size="lg" />
        <span class="w-full truncate text-sm">{file}</span>
        <span class="-mt-2 text-xs text-muted-foreground">{family_name(family(file))}</span>
      </li>
    </ul>
    """
  end
end
