defmodule MojaUI.Examples.InputGroup.Spinner do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputGroup
  import MojaUI.Components.Spinner

  def title, do: dgettext("examples", "Spinner")

  def description,
    do: dgettext("examples", "Show that the server is still looking.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-4">
      <.input_group>
        <.input_group_input
          name="check"
          value="corner-supplies"
          readonly
          aria-label={dgettext("examples", "Page address")}
        />
        <.input_group_addon align="inline-end">
          <.spinner label={dgettext("examples", "Checking")} />
        </.input_group_addon>
      </.input_group>
      <.input_group>
        <.input_group_input
          name="save"
          disabled
          aria-label={dgettext("examples", "Note")}
          placeholder={dgettext("examples", "Saving your note…")}
        />
        <.input_group_addon align="inline-end">
          <.spinner label={dgettext("examples", "Saving")} />
        </.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
