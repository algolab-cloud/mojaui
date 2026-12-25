defmodule MojaUI.Examples.SidebarDialog.Loading do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarDialog

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "While a section loads")

  @impl true
  def update(assigns, socket) do
    # `?open=1` opens it at once, for the gallery's preview.
    opened? = get_in(assigns, [:query, "open"]) == "1"

    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:open, fn -> opened? end)
     |> assign_new(:section, fn -> "alerts" end)}
  end

  @impl true
  def handle_event("open", %{"open" => open}, socket), do: {:noreply, assign(socket, open: open)}
  def handle_event("section", %{"id" => id}, socket), do: {:noreply, assign(socket, section: id)}
  def handle_event("save", _params, socket), do: {:noreply, assign(socket, open: false)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full justify-center p-6">
      <.sidebar_dialog
        id={"#{@id}-settings"}
        title={dgettext("examples", "Settings")}
        description={dgettext("examples", "Change how the app looks and what it tells you.")}
        sections={sections()}
        section={@section}
        on_section="section"
        open={@open}
        on_open_change="open"
        target={@myself}
        loading
      >
        <:trigger>{dgettext("examples", "Open the settings")}</:trigger>
      </.sidebar_dialog>
    </div>
    """
  end

  defp sections do
    [
      %{id: "alerts", label: dgettext("examples", "Notifications"), icon: "bell"},
      %{id: "look", label: dgettext("examples", "Appearance"), icon: "palette"},
      %{id: "region", label: dgettext("examples", "Language and region"), icon: "globe"},
      %{id: "privacy", label: dgettext("examples", "Privacy"), icon: "lock"},
      %{id: "audio", label: dgettext("examples", "Sound"), icon: "phone"},
      %{id: "advanced", label: dgettext("examples", "Advanced"), icon: "settings"}
    ]
  end
end
