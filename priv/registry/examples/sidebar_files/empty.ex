defmodule MojaUI.Examples.SidebarFiles.Empty do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarFiles
  import MojaUI.Components.Button
  import MojaUI.Components.Empty
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A project with no files")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_files
        id={"#{@id}-app"}
        files={[]}
        breadcrumb={[%{label: dgettext("examples", "New project")}]}
        shortcut={false}
        cookie={false}
        class="h-full min-h-0 [&>main]:overflow-auto"
        sidebar_class="absolute h-full"
      >
        <.empty class="m-auto">
          <.empty_header>
            <.empty_media variant="icon"><.icon name="folder" /></.empty_media>
            <.empty_title>{dgettext("examples", "No files yet")}</.empty_title>
            <.empty_description>
              {dgettext("examples", "Add the first one, or bring a folder from your computer.")}
            </.empty_description>
          </.empty_header>
          <.empty_content>
            <.button size="sm">{dgettext("examples", "Add a file")}</.button>
          </.empty_content>
        </.empty>
      </.sidebar_files>
    </div>
    """
  end
end
