defmodule MojaUI.Examples.Spinner.Button do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Button")

  def description,
    do: dgettext("examples", "A loading button shows the spinner and cannot be pressed again.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap gap-3">
      <.button loading>{dgettext("examples", "Saving")}</.button>
      <.button loading variant="outline">{dgettext("examples", "Sending")}</.button>
      <.button loading variant="secondary">{dgettext("examples", "Loading")}</.button>
    </div>
    """
  end
end
