defmodule MojaUI.Examples.Progress.Values do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Progress

  def title, do: dgettext("examples", "Values")

  def description,
    do: dgettext("examples", "Bars at several stages.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-6 p-6">
      <.progress id={"#{@id}-empty"} value={0} label={dgettext("examples", "Not started")} />
      <.progress id={"#{@id}-third"} value={33} label={dgettext("examples", "A third done")} />
      <.progress id={"#{@id}-most"} value={72} label={dgettext("examples", "Nearly there")} />
      <.progress id={"#{@id}-full"} value={100} label={dgettext("examples", "Finished")} />
      <.progress
        id={"#{@id}-max"}
        value={3}
        max={12}
        label={dgettext("examples", "Three of twelve steps")}
      />
    </div>
    """
  end
end
