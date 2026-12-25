defmodule MojaUI.Examples.NumberInput.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Input
  import MojaUI.Components.Label
  import MojaUI.Components.NumberInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Number input")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A number with a step down and a step up button, in two sizes.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-quantity"}>{dgettext("examples", "Quantity")}</.label>
        <.number_input id={"#{@id}-quantity"} name="quantity" value={1} />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-name"}>{dgettext("examples", "Name")}</.label>
        <.input id={"#{@id}-name"} name="name" placeholder={dgettext("examples", "Your name")} />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-small"}>{dgettext("examples", "Small")}</.label>
        <.number_input id={"#{@id}-small"} name="small" size="sm" value={3} />
      </div>
    </div>
    """
  end
end
