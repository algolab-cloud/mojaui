defmodule MojaUI.Examples.DropdownMenu.Destructive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Icon trigger and a destructive item")

  def description,
    do: dgettext("examples", "A red item for what cannot be undone.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, chosen: nil)}

  def handle_event("row_action", %{"value" => value}, socket) do
    {:noreply, assign(socket, :chosen, value)}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-4">
      <span class="text-sm">{dgettext("examples", "Invoice 0042")}</span>
      <.dropdown_menu id="row-menu">
        <.dropdown_menu_trigger label={dgettext("examples", "More actions")} />
        <.dropdown_menu_content align="end">
          <.dropdown_menu_item on_select="row_action" value="duplicate" target={@myself}>
            <.icon name="copy" />
            {dgettext("examples", "Duplicate")}
          </.dropdown_menu_item>
          <.dropdown_menu_item on_select="row_action" value="share" target={@myself}>
            <.icon name="external-link" />
            {dgettext("examples", "Share")}
          </.dropdown_menu_item>
          <.dropdown_menu_separator />
          <.dropdown_menu_item
            variant="destructive"
            on_select="row_action"
            value="delete"
            target={@myself}
          >
            <.icon name="x" />
            {dgettext("examples", "Delete")}
          </.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>
      <span id="row-menu-chosen" class="text-sm text-muted-foreground">
        {@chosen && dgettext("examples", "Chosen: %{value}", value: @chosen)}
      </span>
    </div>
    """
  end
end
