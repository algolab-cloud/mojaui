defmodule MojaUI.Examples.Panel.Columns do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Panel

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Facts in columns")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Each label stands above its value, in as many columns as fit.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.panel id="panel-columns">
        <:header title={dgettext("examples", "December estimate")} />
        <.facts layout="columns">
          <:row label={dgettext("examples", "Plan")}>{"TZS 350,000"}</:row>
          <:row label={dgettext("examples", "Total")}>{"TZS 413,142"}</:row>
          <:row label={dgettext("examples", "Today")}>{"TZS 12,400"}</:row>
          <:row label={dgettext("examples", "Calls")}>{"128"}</:row>
        </.facts>
      </.panel>
    </div>
    """
  end
end
