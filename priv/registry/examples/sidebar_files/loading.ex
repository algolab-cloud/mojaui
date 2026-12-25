defmodule MojaUI.Examples.SidebarFiles.Loading do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarFiles

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "While the files load")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_files
        id={"#{@id}-app"}
        files={[]}
        breadcrumb={[%{label: dgettext("examples", "Opening the project")}]}
        loading
        shortcut={false}
        cookie={false}
        class="h-full min-h-0 [&>main]:overflow-auto"
        sidebar_class="absolute h-full"
      >
        <p role="status" class="text-sm text-muted-foreground">
          {dgettext("examples", "One moment, please.")}
        </p>
      </.sidebar_files>
    </div>
    """
  end
end
