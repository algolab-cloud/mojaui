defmodule MojaUI.Examples.ListState.Empty do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.ListState

  @impl true
  def title, do: dgettext("examples", "Nothing to show")

  @impl true
  def description,
    do: dgettext("examples", "What to show when a list has no rows, with the next step.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.list_empty
        class="border"
        icon="phone"
        title={dgettext("examples", "No calls yet")}
        description={dgettext("examples", "Calls to your number will show up here.")}
      >
        <:action>
          <.button variant="outline">{dgettext("examples", "Make a test call")}</.button>
        </:action>
      </.list_empty>
    </div>
    """
  end
end
