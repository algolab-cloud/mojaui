defmodule MojaUI.Examples.Empty.Outline do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Empty
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Outline")

  def description,
    do: dgettext("examples", "A dashed border marks a place to drop or add something.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.empty class="border border-dashed">
        <.empty_header>
          <.empty_media variant="icon"><.icon name="upload" class="size-6" /></.empty_media>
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
