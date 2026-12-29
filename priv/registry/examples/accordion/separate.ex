defmodule MojaUI.Examples.Accordion.Separate do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Accordion

  def title, do: dgettext("examples", "Separate boxes")

  def description,
    do: dgettext("examples", "Each item is a box of its own, and a plus turns to a cross.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-lg p-6">
      <.accordion :let={a} id="accordion-separate" value="billing" variant="separate">
        <.accordion_item {a} value="billing">
          <.accordion_trigger icon="plus">
            {dgettext("examples", "How does billing work?")}
          </.accordion_trigger>
          <.accordion_content>
            {dgettext("examples", "You are billed on the first of each month for the seats you used.")}
          </.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="security">
          <.accordion_trigger icon="plus">
            {dgettext("examples", "Is my data safe?")}
          </.accordion_trigger>
          <.accordion_content>
            {dgettext(
              "examples",
              "Data is encrypted on the way and at rest, and backed up every night."
            )}
          </.accordion_content>
        </.accordion_item>
      </.accordion>
    </div>
    """
  end
end
