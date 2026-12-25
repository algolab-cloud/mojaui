defmodule MojaUI.Examples.InputGroup.InlineStart do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Inline start")

  def description,
    do: dgettext("examples", "An addon before the text, the default place.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.input_group>
        <.input_group_addon align="inline-start"><.icon name="mail" /></.input_group_addon>
        <.input_group_input
          name="email"
          type="email"
          aria-label={dgettext("examples", "Email")}
          placeholder={dgettext("examples", "name@example.com")}
        />
      </.input_group>
    </div>
    """
  end
end
