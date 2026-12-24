defmodule MojaUI.Examples.Accordion.Card do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Accordion
  import MojaUI.Components.Card

  def title, do: dgettext("examples", "Inside a card")

  def description,
    do: dgettext("examples", "An accordion as the body of a card, under its own heading.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md p-6">
      <.card>
        <.card_header>
          <.card_title>{dgettext("examples", "Subscription and billing")}</.card_title>
          <.card_description>{dgettext("examples", "Answers about your plan.")}</.card_description>
        </.card_header>
        <.card_content>
          <.accordion :let={a} id="accordion-card" value="plans">
            <.accordion_item {a} value="plans">
              <.accordion_trigger>
                {dgettext("examples", "What plans do you offer?")}
              </.accordion_trigger>
              <.accordion_content>
                {dgettext(
                  "examples",
                  "Starter for one branch, Team for up to ten and Business for more."
                )}
              </.accordion_content>
            </.accordion_item>
            <.accordion_item {a} value="change">
              <.accordion_trigger>{dgettext("examples", "Can I change my plan?")}</.accordion_trigger>
              <.accordion_content>
                {dgettext("examples", "At any time. The difference is added to your next bill.")}
              </.accordion_content>
            </.accordion_item>
            <.accordion_item {a} value="cancel">
              <.accordion_trigger>{dgettext("examples", "How do I cancel?")}</.accordion_trigger>
              <.accordion_content>
                {dgettext("examples", "From billing settings. You keep access until the period ends.")}
              </.accordion_content>
            </.accordion_item>
          </.accordion>
        </.card_content>
      </.card>
    </div>
    """
  end
end
