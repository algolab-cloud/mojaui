defmodule MojaUI.Examples.NumberInput.Controls do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.NumberInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Buttons and movement")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "Both buttons at the end, or none, and a number that moves as it is stepped."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-split"}>{dgettext("examples", "One at each end")}</.label>
        <.number_input id={"#{@id}-split"} name="split" value={2} animate />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-end"}>{dgettext("examples", "Both at the end")}</.label>
        <.number_input
          id={"#{@id}-end"}
          name="end"
          value={12}
          min={0}
          controls="end"
          variant="filled"
          animate
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-none"}>{dgettext("examples", "No buttons")}</.label>
        <.number_input
          id={"#{@id}-none"}
          name="none"
          value={5}
          controls="none"
          variant="underline"
        />
      </div>
    </div>
    """
  end
end
