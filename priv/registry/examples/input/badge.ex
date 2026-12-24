defmodule MojaUI.Examples.Input.Badge do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Input
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "With a badge")

  def description,
    do: dgettext("examples", "A badge beside the label marks a field as new or optional.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-2">
      <div class="flex items-center gap-2">
        <.label for={"#{@id}-code"}>{dgettext("examples", "Discount code")}</.label>
        <.badge variant="secondary" class="ms-auto">{dgettext("examples", "Optional")}</.badge>
      </div>
      <.input id={"#{@id}-code"} name="code" />
    </div>
    """
  end
end
