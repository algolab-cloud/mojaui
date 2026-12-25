defmodule MojaUI.Examples.Input.ButtonGroup do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Button group")

  def description,
    do: dgettext("examples", "Join the input and its button into one control.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.button_group label={dgettext("examples", "Track a parcel")} class="w-full">
        <.input
          name="parcel"
          aria-label={dgettext("examples", "Parcel number")}
          placeholder={dgettext("examples", "Parcel number")}
        />
        <.button variant="outline">{dgettext("examples", "Track")}</.button>
      </.button_group>
    </div>
    """
  end
end
