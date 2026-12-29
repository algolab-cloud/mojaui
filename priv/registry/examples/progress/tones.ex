defmodule MojaUI.Examples.Progress.Tones do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Progress

  def title, do: dgettext("examples", "Sizes and tones")

  def description,
    do:
      dgettext(
        "examples",
        "Three heights, four colours, and bars that fill when they first show."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-5">
      <.progress
        value={82}
        size="sm"
        animate
        label={dgettext("examples", "Storage used")}
        tone="neutral"
      />
      <.progress value={64} animate label={dgettext("examples", "Uploading photos")} />
      <.progress value={100} animate tone="success" label={dgettext("examples", "Finished")} />
      <.progress
        value={38}
        size="lg"
        animate
        tone="destructive"
        label={dgettext("examples", "Upload stopped")}
      />
    </div>
    """
  end
end
