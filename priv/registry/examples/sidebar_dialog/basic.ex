defmodule MojaUI.Examples.SidebarDialog.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarDialog
  import MojaUI.Components.Button
  import MojaUI.Components.NativeSelect
  import MojaUI.Components.Switch

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Settings in a window")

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
      >
        <:trigger>{dgettext("examples", "Open the settings")}</:trigger>
        <.fields section={@section} />
        <:footer>
          <.button size="sm" phx-click="save" phx-target={@myself}>
            {dgettext("examples", "Save")}
          </.button>
        </:footer>
      </.sidebar_dialog>
    </div>
    """
  end

  attr :section, :string, required: true

  defp fields(%{section: "alerts"} = assigns) do
    ~H"""
    <div class="divide-y">
      <.row
        :for={
          {name, text, note, on} <- [
            {"orders", dgettext("examples", "New orders"),
             dgettext("examples", "As soon as one comes in."), true},
            {"stock", dgettext("examples", "Low stock"),
             dgettext("examples", "When a product is nearly finished."), true},
            {"day", dgettext("examples", "Daily summary"),
             dgettext("examples", "One email every evening."), false},
            {"news", dgettext("examples", "News about the app"),
             dgettext("examples", "A few times a year."), false}
          ]
        }
        name={name}
        text={text}
        note={note}
      >
        <.switch id={"alerts-" <> name} name={name} checked={on} />
      </.row>
    </div>
    """
  end

  defp fields(%{section: "look"} = assigns) do
    ~H"""
    <div class="divide-y">
      <.row
        name="theme"
        text={dgettext("examples", "Theme")}
        note={dgettext("examples", "Dark is easier on the eyes at night.")}
      >
        <.native_select
          id="look-theme"
          name="theme"
          value="auto"
          options={[
            {dgettext("examples", "As the computer"), "auto"},
            {dgettext("examples", "Light"), "light"},
            {dgettext("examples", "Dark"), "dark"}
          ]}
        />
      </.row>
      <.row
        name="dense"
        text={dgettext("examples", "Smaller rows")}
        note={dgettext("examples", "More of a list fits on the screen.")}
      >
        <.switch id="look-dense" name="dense" checked={false} />
      </.row>
    </div>
    """
  end

  defp fields(assigns) do
    ~H"""
    <p class="text-sm text-muted-foreground">
      {dgettext("examples", "The fields of this section go here.")}
    </p>
    """
  end

  attr :name, :string, required: true
  attr :text, :string, required: true
  attr :note, :string, required: true
  slot :inner_block, required: true

  defp row(assigns) do
    ~H"""
    <div class="flex items-center justify-between gap-6 py-4 text-sm first:pt-0">
      <div class="grid gap-0.5">
        <label for={field_id(@name)} class="font-medium">{@text}</label>
        <span class="text-muted-foreground">{@note}</span>
      </div>
      {render_slot(@inner_block)}
    </div>
    """
  end

  defp field_id(name) when name in ~w(theme dense), do: "look-" <> name
  defp field_id(name), do: "alerts-" <> name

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
