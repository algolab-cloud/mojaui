defmodule MojaUI.Examples.Gantt.States do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Gantt

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Nothing yet, and loading")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext("examples", "What shows before there are tasks, and while they are on their way.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full gap-6">
      <.gantt id="gantt-empty" label={dgettext("examples", "An empty plan")} tasks={[]}>
        <:empty>
          <div class="grid justify-items-center gap-3 py-8 text-center">
            <p class="font-medium">{dgettext("examples", "No tasks yet")}</p>
            <p class="text-muted-foreground">
              {dgettext("examples", "Add the first one and the time line appears.")}
            </p>
            <.button size="sm">{dgettext("examples", "Add a task")}</.button>
          </div>
        </:empty>
      </.gantt>
      <.gantt id="gantt-loading" label={dgettext("examples", "A plan on its way")} tasks={[]} loading />
    </div>
    """
  end
end
