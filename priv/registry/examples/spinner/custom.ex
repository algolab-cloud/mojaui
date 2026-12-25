defmodule MojaUI.Examples.Spinner.Custom do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Spinner

  def title, do: dgettext("examples", "Colour and speed")

  def description,
    do:
      dgettext(
        "examples",
        "A text colour class changes the colour; an animation class changes the speed."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-6">
      <.spinner size="lg" />
      <.spinner size="lg" class="text-muted-foreground" />
      <.spinner size="lg" class="text-success [animation-duration:2s]" />
    </div>
    """
  end
end
