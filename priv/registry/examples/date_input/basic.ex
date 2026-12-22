defmodule MojaUI.Examples.DateInput.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DateInput
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A date")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-6">
      <div class="grid gap-2">
        <.label id={"#{@id}-birth-label"} for={"#{@id}-birth"}>
          {dgettext("examples", "Date of birth")}
        </.label>
        <.date_input id={"#{@id}-birth"} name="birth" value="1994-03-08" />
      </div>
      <div class="grid gap-2">
        <.label id={"#{@id}-issued-label"} for={"#{@id}-issued"}>
          {dgettext("examples", "Date of issue")}
        </.label>
        <.date_input id={"#{@id}-issued"} name="issued" />
      </div>
    </div>
    """
  end
end
