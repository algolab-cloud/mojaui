defmodule MojaUI.Examples.DropdownMenu.Remount do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Items from the server")

  def description,
    do: dgettext("examples", "The menu mounts again when the server changes its items.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, projects: [project(1), project(2)])}

  defp project(n), do: dgettext("examples", "Project %{n}", n: n)

  def handle_event("add", _params, socket) do
    projects = socket.assigns.projects
    {:noreply, assign(socket, :projects, projects ++ [project(length(projects) + 1)])}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-4">
      <.dropdown_menu id="projects-menu" remount_on={@projects}>
        <.dropdown_menu_trigger>
          <.button variant="outline">
            {dgettext("examples", "Projects")}
            <.icon name="chevron-down" class="size-4 opacity-50" />
          </.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content>
          <.dropdown_menu_item :for={project <- @projects} value={project}>
            {project}
          </.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
      <.button variant="ghost" id="projects-add" phx-click="add" phx-target={@myself}>
        <.icon name="plus" />
        {dgettext("examples", "Add a project")}
      </.button>
    </div>
    """
  end
end
