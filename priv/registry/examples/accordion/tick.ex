defmodule MojaUI.Examples.Accordion.Tick do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Accordion

  @impl true
  def title, do: dgettext("examples", "Open across server updates")

  # The docs route ticks this example once a second, so the browser tests can
  # check that an open item stays open while the server patches it.
  @impl true
  def tick?, do: true

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6" data-tick={@tick}>
      <.accordion :let={a} id="accordion-tick" type="single" class="w-full max-w-lg">
        <.accordion_item {a} value="counter">
          <.accordion_trigger>
            {dgettext("examples", "A counter the server updates")}
          </.accordion_trigger>
          <.accordion_content>
            <p id="accordion-tick-count">
              {dgettext("examples", "Server updates: %{count}", count: @tick)}
            </p>
          </.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="static">
          <.accordion_trigger>
            {dgettext("examples", "A section that never changes")}
          </.accordion_trigger>
          <.accordion_content>
            {dgettext("examples", "Open this one: the first closes by itself.")}
          </.accordion_content>
        </.accordion_item>
      </.accordion>
    </div>
    """
  end
end
