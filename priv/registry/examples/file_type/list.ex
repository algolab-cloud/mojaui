defmodule MojaUI.Examples.FileType.List do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FileType

  @files [
    {"contracts/", nil},
    {"lease-2026.pdf", "240 kB"},
    {"rent-by-month.xlsx", "38 kB"},
    {"roof-after-the-rain.jpg", "2.1 MB"},
    {"meeting.m4a", "11 MB"}
  ]

  @impl true
  def title, do: dgettext("examples", "In a list of files")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The icon says nothing to a screen reader: the name and the kind are text."
      )

  @impl true
  def render(assigns) do
    assigns = assign(assigns, files: @files)

    ~H"""
    <ul id={@id} class="w-full max-w-md divide-y rounded-lg border">
      <li :for={{file, size} <- @files} class="flex items-center gap-3 p-3">
        <.file_type name={file} variant="tile" />
        <span class="grid min-w-0 flex-1">
          <span class="truncate text-sm font-medium">{file}</span>
          <span class="text-xs text-muted-foreground">{family_name(family(file))}</span>
        </span>
        <span :if={size} class="text-sm text-muted-foreground tabular-nums">{size}</span>
      </li>
    </ul>
    """
  end
end
