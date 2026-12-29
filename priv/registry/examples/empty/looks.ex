defmodule MojaUI.Examples.Empty.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Empty
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "A small one that comes in")

  def description,
    do:
      dgettext(
        "examples",
        "A dashed frame, less room, a drawing of three tiles, and parts that come in one after the other."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-2xl gap-4 sm:grid-cols-2">
      <.empty variant="outline" size="sm" animate>
        <.empty_header>
          <.empty_media variant="stack"><.icon name="file-text" class="size-6" /></.empty_media>
          <.empty_title>{dgettext("examples", "No files yet")}</.empty_title>
          <.empty_description>
            {dgettext("examples", "Upload a file to share it with the team.")}
          </.empty_description>
        </.empty_header>
        <.empty_content>
          <.button variant="outline" size="sm">{dgettext("examples", "Upload a file")}</.button>
        </.empty_content>
      </.empty>
      <.empty variant="muted" size="sm">
        <.empty_header>
          <.empty_media variant="icon"><.icon name="bell" class="size-6" /></.empty_media>
          <.empty_title>{dgettext("examples", "No reminders today")}</.empty_title>
          <.empty_description>
            {dgettext("examples", "New ones show up here in the morning.")}
          </.empty_description>
        </.empty_header>
      </.empty>
    </div>
    """
  end
end
