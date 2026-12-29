defmodule MojaUI.Examples.FileType.Unknown do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FileType

  @impl true
  def title, do: dgettext("examples", "MIME types and unknown files")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "A name that says nothing is helped by the MIME type. A file nobody knows still gets a page."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <dl id={@id} class="grid gap-4 text-sm">
      <div class="flex items-center gap-4">
        <dt class="flex w-44 items-center gap-4">
          <.file_type name="scan" type="image/png" size="lg" />
          {dgettext("examples", "scan")}
        </dt>
        <dd class="text-muted-foreground"><code>{"image/png"}</code></dd>
      </div>
      <div class="flex items-center gap-4">
        <dt class="flex w-44 items-center gap-4">
          <.file_type
            name="report"
            type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
            size="lg"
          />
          {dgettext("examples", "report")}
        </dt>
        <dd class="text-muted-foreground"><code>{"…spreadsheetml.sheet"}</code></dd>
      </div>
      <div class="flex items-center gap-4">
        <dt class="flex w-44 items-center gap-4">
          <.file_type name="backup.q3x" size="lg" label={dgettext("examples", "Unknown file")} />
          {"backup.q3x"}
        </dt>
        <dd class="text-muted-foreground">{dgettext("examples", "no type")}</dd>
      </div>
      <div class="flex items-center gap-4">
        <dt class="flex w-44 items-center gap-4">
          <.file_type size="lg" />
          {dgettext("examples", "no name")}
        </dt>
        <dd class="text-muted-foreground">{dgettext("examples", "no type")}</dd>
      </div>
    </dl>
    """
  end
end
