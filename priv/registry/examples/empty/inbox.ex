defmodule MojaUI.Examples.Empty.Inbox do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Empty
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Empty inbox")

  def description,
    do: dgettext("examples", "A dashed box with an icon, a title and an action.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full p-6">
      <.empty class="border">
        <.empty_header>
          <.empty_media variant="icon"><.icon name="inbox" class="size-6" /></.empty_media>
          <.empty_title>{dgettext("examples", "Your inbox is empty")}</.empty_title>
          <.empty_description>
            {dgettext("examples", "New messages will show up here. You can also")}
            <a href="#compose">{dgettext("examples", "write the first one")}</a>.
          </.empty_description>
        </.empty_header>
        <.empty_content>
          <div class="flex flex-wrap justify-center gap-2">
            <.button>{dgettext("examples", "Write a message")}</.button>
            <.button variant="outline">{dgettext("examples", "Import messages")}</.button>
          </div>
        </.empty_content>
      </.empty>
    </div>
    """
  end
end
