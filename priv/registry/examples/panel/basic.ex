defmodule MojaUI.Examples.Panel.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Panel

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Boxed panel")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A panel with a heading, rows of facts and a footer.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.panel id="panel-boxed" class="max-w-xl">
        <:header
          title={dgettext("examples", "December estimate")}
          description={dgettext("examples", "Up to 2 December")}
        >
          <.button size="sm" variant="outline">{dgettext("examples", "Details")}</.button>
        </:header>
        <.facts>
          <:row label={dgettext("examples", "Plan")}>{"TZS 350,000"}</:row>
          <:row label={dgettext("examples", "Calls")}>{"TZS 63,142"}</:row>
          <:row label={dgettext("examples", "Total")}>
            <b>{"TZS 413,142"}</b>
          </:row>
        </.facts>
        <:footer>{dgettext("examples", "Prices include VAT.")}</:footer>
      </.panel>
    </div>
    """
  end
end
