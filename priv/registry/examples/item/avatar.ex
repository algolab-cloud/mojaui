defmodule MojaUI.Examples.Item.Avatar do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar
  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Item

  def title, do: dgettext("examples", "Avatar")

  def description,
    do: dgettext("examples", "Initials or a picture for a person or a team.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-4">
      <.item variant="outline">
        <.item_media>
          <.avatar>
            <.avatar_fallback>{"FD"}</.avatar_fallback>
          </.avatar>
        </.item_media>
        <.item_content>
          <.item_title>{dgettext("examples", "Front desk")}</.item_title>
          <.item_description>
            {dgettext("examples", "Answering calls until 18:00.")}
          </.item_description>
        </.item_content>
        <.item_actions>
          <.button size="icon-sm" variant="ghost" label={dgettext("examples", "Add a person")}><.icon name="plus" /></.button>
        </.item_actions>
      </.item>
      <.item variant="outline">
        <.item_media>
          <.avatar_group>
            <.avatar>
              <.avatar_fallback>{"SA"}</.avatar_fallback>
            </.avatar>
            <.avatar>
              <.avatar_fallback>{"DL"}</.avatar_fallback>
            </.avatar>
            <.avatar>
              <.avatar_fallback>{"AC"}</.avatar_fallback>
            </.avatar>
          </.avatar_group>
        </.item_media>
        <.item_content>
          <.item_title>{dgettext("examples", "Three teams")}</.item_title>
          <.item_description>
            {dgettext("examples", "Sales, delivery and accounts.")}
          </.item_description>
        </.item_content>
      </.item>
    </div>
    """
  end
end
