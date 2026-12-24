defmodule MojaUI.Examples.Label.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Input
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "Label")

  def description,
    do: dgettext("examples", "A label linked to its control with for.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-name"}>{dgettext("examples", "Full name")}</.label>
        <.input id={"#{@id}-name"} placeholder={dgettext("examples", "Amina Juma")} />
      </div>
      <div class="group grid gap-2" data-disabled="true">
        <.label for={"#{@id}-phone"}>
          {dgettext("examples", "Phone, dimmed in a disabled group")}
        </.label>
        <.input id={"#{@id}-phone"} type="tel" disabled />
      </div>
    </div>
    """
  end
end
