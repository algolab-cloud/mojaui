defmodule MojaUI.Examples.Empty.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Empty
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Centred content reads from the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-xl p-6">
      <.empty>
        <.empty_header>
          <.empty_media variant="icon"><.icon name="inbox" class="size-6" /></.empty_media>
          <.empty_title>{dgettext("examples", "No messages")}</.empty_title>
          <.empty_description>{dgettext("examples", "New messages show here.")}</.empty_description>
        </.empty_header>
        <.empty_content>
          <.button size="sm">{dgettext("examples", "Write a message")}</.button>
        </.empty_content>
      </.empty>
    </div>
    """
  end
end
