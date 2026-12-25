defmodule MojaUI.Examples.Panel.Open do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Panel

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Open, without a box")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The same content without the box.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex max-w-xl flex-col gap-8 p-6">
      <.band
        title={dgettext("examples", "Today")}
        note={dgettext("examples", "Updated a minute ago")}
      />
      <.panel id="panel-open" framed={false}>
        <:header
          title={dgettext("examples", "December estimate")}
          description={dgettext("examples", "Up to 2 December")}
        />
        <.facts>
          <:row label={dgettext("examples", "Plan")}>{"TZS 350,000"}</:row>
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
