defmodule MojaUI.Examples.Accordion.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Accordion

  def title, do: dgettext("examples", "Right to left")

  def description,
    do:
      dgettext(
        "examples",
        "With `dir=\"rtl\"` the headings start on the right and the arrows move to the left."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-lg p-6">
      <.accordion :let={a} id="accordion-rtl" value="reset">
        <.accordion_item {a} value="reset">
          <.accordion_trigger>
            {dgettext("examples", "How do I reset my password?")}
          </.accordion_trigger>
          <.accordion_content>
            {dgettext("examples", "Press \"Forgot password\" and follow the link we email you.")}
          </.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="pay">
          <.accordion_trigger>{dgettext("examples", "How can I pay?")}</.accordion_trigger>
          <.accordion_content>
            {dgettext("examples", "By mobile money, bank card or bank transfer.")}
          </.accordion_content>
        </.accordion_item>
      </.accordion>
    </div>
    """
  end
end
