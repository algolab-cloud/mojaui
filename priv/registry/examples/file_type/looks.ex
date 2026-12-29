defmodule MojaUI.Examples.FileType.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FileType

  @files ~w(lease.pdf rent.xlsx roof.jpg call.mp3 rooms.json)

  @impl true
  def title, do: dgettext("examples", "Variants, sizes and tones")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "Five variants in five sizes, in the family's colour, grey or the text's."
      )

  @impl true
  def render(assigns) do
    assigns = assign(assigns, files: @files)

    ~H"""
    <div id={@id} class="grid gap-6">
      <div class="grid gap-4">
        <div
          :for={variant <- ~w(page tile solid label plain)}
          data-variant={variant}
          class="flex flex-wrap items-center gap-3"
        >
          <code class="w-14 text-xs text-muted-foreground">{variant}</code>
          <.file_type :for={file <- @files} name={file} variant={variant} />
        </div>
      </div>
      <div class="flex flex-wrap items-end gap-4 border-t pt-6">
        <.file_type :for={size <- ~w(xs sm default lg xl)} name="lease.pdf" size={size} />
        <.file_type
          :for={size <- ~w(xs sm default lg xl)}
          name="rent.xlsx"
          variant="tile"
          size={size}
        />
      </div>
      <div class="flex flex-wrap items-center gap-4 border-t pt-6">
        <.file_type name="lease.pdf" tone="neutral" extension />
        <.file_type name="roof.jpg" tone="neutral" variant="tile" />
        <span class="flex items-center gap-2 text-sm text-link">
          <.file_type name="guide.epub" tone="current" variant="plain" size="xs" />
          {dgettext("examples", "Read the guide")}
        </span>
      </div>
    </div>
    """
  end
end
