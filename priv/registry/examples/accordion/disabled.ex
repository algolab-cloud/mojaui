defmodule MojaUI.Examples.Accordion.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Accordion

  def title, do: dgettext("examples", "Disabled item")

  def description,
    do:
      dgettext(
        "examples",
        "A plan the person cannot open yet: the heading is dimmed and takes no clicks."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-lg p-6">
      <.accordion :let={a} id="accordion-disabled">
        <.accordion_item {a} value="history">
          <.accordion_trigger>{dgettext("examples", "Can I see my past orders?")}</.accordion_trigger>
          <.accordion_content>
            {dgettext("examples", "Yes. Every order from the last two years is in your account.")}
          </.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="premium" inert>
          <.accordion_trigger aria-disabled="true" class="pointer-events-none opacity-50">
            {dgettext("examples", "Premium reports (not in your plan)")}
          </.accordion_trigger>
          <.accordion_content>{dgettext("examples", "Upgrade to read them.")}</.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="email">
          <.accordion_trigger>
            {dgettext("examples", "How do I change my email address?")}
          </.accordion_trigger>
          <.accordion_content>
            {dgettext(
              "examples",
              "Open your profile, type the new address and confirm the message we send there."
            )}
          </.accordion_content>
        </.accordion_item>
      </.accordion>
    </div>
    """
  end
end
