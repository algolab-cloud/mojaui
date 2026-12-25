defmodule MojaUI.Examples.Accordion.Tick do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Accordion

  def title, do: dgettext("examples", "Open across server updates")

  def description,
    do:
      dgettext(
        "examples",
        "The server updates the page every second and the open section stays open."
      )

  # The docs route ticks this example once a second, so the browser tests can
  # check that an open item stays open while the server patches it.
  def tick?, do: true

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
