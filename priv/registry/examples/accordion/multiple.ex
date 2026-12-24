defmodule MojaUI.Examples.Accordion.Multiple do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Accordion

  def title, do: dgettext("examples", "Several open at once")

  def description,
    do:
      dgettext("examples", "With `type=\"multiple\"`, any number of sections stay open together.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.accordion
        :let={a}
        id="accordion-multiple"
        type="multiple"
        value={["notifications", "privacy"]}
        class="w-full max-w-lg"
      >
        <.accordion_item {a} value="notifications">
          <.accordion_trigger>{dgettext("examples", "Notifications")}</.accordion_trigger>
          <.accordion_content>
            {dgettext("examples", "Choose which events send you an email or an SMS.")}
          </.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="privacy">
          <.accordion_trigger>{dgettext("examples", "Privacy")}</.accordion_trigger>
          <.accordion_content>
            {dgettext("examples", "Decide who can see your name and your activity.")}
          </.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="language">
          <.accordion_trigger>{dgettext("examples", "Language")}</.accordion_trigger>
          <.accordion_content>
            {dgettext("examples", "Switch the app between English and Kiswahili.")}
          </.accordion_content>
        </.accordion_item>
      </.accordion>
    </div>
    """
  end
end
