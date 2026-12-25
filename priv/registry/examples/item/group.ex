defmodule MojaUI.Examples.Item.Group do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar
  import MojaUI.Components.Item

  def title, do: dgettext("examples", "Group")

  def description,
    do: dgettext("examples", "Several items with separators read as one list.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.item_group role="list">
        <div
          :for={
            {mark, name, note, last} <- [
              {"SA", dgettext("examples", "Sales"), dgettext("examples", "4 people online"), false},
              {"DL", dgettext("examples", "Delivery"), dgettext("examples", "2 people online"),
               false},
              {"AC", dgettext("examples", "Accounts"), dgettext("examples", "Nobody online"), true}
            ]
          }
          role="listitem"
        >
          <.item>
            <.item_media>
              <.avatar>
                <.avatar_fallback>{mark}</.avatar_fallback>
              </.avatar>
            </.item_media>
            <.item_content>
              <.item_title>{name}</.item_title>
              <.item_description>{note}</.item_description>
            </.item_content>
          </.item>
          <.item_separator :if={!last} />
        </div>
      </.item_group>
    </div>
    """
  end
end
