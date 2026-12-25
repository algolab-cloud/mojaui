defmodule MojaUI.Examples.Item.List do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Item
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "List with actions")

  def description,
    do: dgettext("examples", "Rows with an icon, a title, a line of help and an action.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-lg p-6">
      <.item_group role="list">
        <div role="listitem">
          <.item>
            <.item_media variant="icon"><.icon name="bell" /></.item_media>
            <.item_content>
              <.item_title>{dgettext("examples", "Notifications")}</.item_title>
              <.item_description>
                {dgettext("examples", "Choose what we tell you about, and how.")}
              </.item_description>
            </.item_content>
            <.item_actions>
              <.button size="sm" variant="outline">{dgettext("examples", "Manage")}</.button>
            </.item_actions>
          </.item>
        </div>
        <.item_separator />
        <div role="listitem">
          <.item>
            <.item_media variant="icon"><.icon name="mail" /></.item_media>
            <.item_content>
              <.item_title>{dgettext("examples", "Email digest")}</.item_title>
              <.item_description>
                {dgettext("examples", "One summary each Monday.")}
              </.item_description>
            </.item_content>
            <.item_actions>
              <.button size="sm" variant="outline">{dgettext("examples", "Manage")}</.button>
            </.item_actions>
          </.item>
        </div>
      </.item_group>
    </div>
    """
  end
end
