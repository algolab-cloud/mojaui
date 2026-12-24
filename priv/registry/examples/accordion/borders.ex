defmodule MojaUI.Examples.Accordion.Borders do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Accordion

  def title, do: dgettext("examples", "With borders")

  def description,
    do:
      dgettext(
        "examples",
        "A border around the whole group and padding in each row, for a settings panel."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-lg p-6">
      <.accordion :let={a} id="accordion-borders" value="billing" class="rounded-lg border">
        <.accordion_item {a} value="billing" class="px-4">
          <.accordion_trigger>{dgettext("examples", "How does billing work?")}</.accordion_trigger>
          <.accordion_content>
            {dgettext("examples", "You are billed on the first of each month for the seats you used.")}
          </.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="security" class="px-4">
          <.accordion_trigger>{dgettext("examples", "Is my data safe?")}</.accordion_trigger>
          <.accordion_content>
            {dgettext(
              "examples",
              "Data is encrypted on the way and at rest, and backed up every night."
            )}
          </.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="tools" class="px-4">
          <.accordion_trigger>
            {dgettext("examples", "Which tools does it connect to?")}
          </.accordion_trigger>
          <.accordion_content>
            {dgettext(
              "examples",
              "Calendars, email and mobile money, each switched on from the settings."
            )}
          </.accordion_content>
        </.accordion_item>
      </.accordion>
    </div>
    """
  end
end
