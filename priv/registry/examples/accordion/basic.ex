defmodule MojaUI.Examples.Accordion.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Accordion

  def title, do: dgettext("examples", "Basic")

  def description,
    do: dgettext("examples", "One question open at a time, the first opened by the server.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.accordion :let={a} id="accordion-basic" type="single" value="delivery" class="w-full max-w-lg">
        <.accordion_item {a} value="delivery">
          <.accordion_trigger>
            {dgettext("examples", "How long does delivery take?")}
          </.accordion_trigger>
          <.accordion_content>
            {dgettext(
              "examples",
              "Orders arrive within 3 to 5 working days. You get a tracking link by SMS the day your order ships."
            )}
          </.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="returns">
          <.accordion_trigger>{dgettext("examples", "Can I return an item?")}</.accordion_trigger>
          <.accordion_content>
            {dgettext(
              "examples",
              "Yes. You can return anything you have not used within 30 days, and we refund the full price."
            )}
          </.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="support">
          <.accordion_trigger>{dgettext("examples", "How do I reach support?")}</.accordion_trigger>
          <.accordion_content>
            {dgettext(
              "examples",
              "Write to the support team from your account, or call us on weekdays between 8:00 and 17:00."
            )}
          </.accordion_content>
        </.accordion_item>
      </.accordion>
    </div>
    """
  end
end
