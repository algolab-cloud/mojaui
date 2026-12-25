defmodule MojaUI.Examples.Message.HeaderFooter do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Message

  def title, do: dgettext("examples", "Header and footer")

  def description,
    do: dgettext("examples", "Who wrote it goes above, what happened to it goes below.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.message align="end">
        <.message_content>
          <.message_header>{dgettext("examples", "Accounts · 14:05")}</.message_header>
          <.bubble>
            <.bubble_content>{dgettext("examples", "Your statement is ready.")}</.bubble_content>
          </.bubble>
          <.message_footer>{dgettext("examples", "Read")}</.message_footer>
        </.message_content>
      </.message>
    </div>
    """
  end
end
