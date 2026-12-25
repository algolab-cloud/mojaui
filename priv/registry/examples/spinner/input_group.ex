defmodule MojaUI.Examples.Spinner.InputGroup do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputGroup
  import MojaUI.Components.Spinner

  def title, do: dgettext("examples", "Input group")

  def description,
    do: dgettext("examples", "A spinner inside an input while the server searches.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.input_group>
        <.input_group_input
          name="q"
          aria-label={dgettext("examples", "Search")}
          placeholder={dgettext("examples", "Search…")}
        />
        <.input_group_addon align="inline-end"><.spinner /></.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
