defmodule MojaUI.Examples.Progress.WithLabel do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Progress

  def title, do: dgettext("examples", "With a visible label")

  def description,
    do: dgettext("examples", "A visible label and percentage above the bar.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-2 p-6">
      <div class="flex items-center justify-between text-sm">
        <span class="font-medium" aria-hidden="true">{dgettext("examples", "Uploading photos")}</span>
        <span class="text-muted-foreground" aria-hidden="true">64%</span>
      </div>
      <.progress id={"#{@id}-bar"} value={64} label={dgettext("examples", "Uploading photos")} />
    </div>
    """
  end
end
