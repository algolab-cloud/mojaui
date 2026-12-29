defmodule MojaUI.Examples.Empty.Hover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Empty
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Movement under the pointer")

  def description,
    do:
      dgettext(
        "examples",
        "The tiles behind the icon fan out while the pointer is on the box."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.empty variant="outline" size="sm">
        <.empty_header>
          <.empty_media variant="stack" hover="spread">
            <.icon name="file-text" class="size-6" />
          </.empty_media>
          <.empty_title>{dgettext("examples", "No files yet")}</.empty_title>
          <.empty_description>
            {dgettext("examples", "Upload a file to share it with the team.")}
          </.empty_description>
        </.empty_header>
        <.empty_content>
          <.button variant="outline" size="sm">{dgettext("examples", "Upload a file")}</.button>
        </.empty_content>
      </.empty>
    </div>
    """
  end
end
