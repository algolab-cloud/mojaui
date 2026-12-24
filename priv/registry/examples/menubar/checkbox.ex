defmodule MojaUI.Examples.Menubar.Checkbox do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Menubar

  def title, do: dgettext("examples", "Checkbox items")

  def description,
    do: dgettext("examples", "Items that stay ticked until pressed again.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:columns, fn -> %{"total" => true, "paid" => false} end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center">
      <.menubar id={"#{@id}-bar"} label={dgettext("examples", "Table options")} class="w-fit">
        <.menubar_menu>
          <.menubar_trigger id={"#{@id}-view"}>{dgettext("examples", "View")}</.menubar_trigger>
          <.menubar_content>
            <.menubar_checkbox_item
              :for={
                {key, label} <- [
                  {"total", dgettext("examples", "Show total")},
                  {"paid", dgettext("examples", "Show paid")}
                ]
              }
              value={key}
              checked={@columns[key]}
              on_change="column"
              target={@myself}
            >
              {label}
            </.menubar_checkbox_item>
          </.menubar_content>
        </.menubar_menu>
      </.menubar>
    </div>
    """
  end

  @impl true
  def handle_event("column", %{"value" => key}, socket),
    do: {:noreply, update(socket, :columns, fn c -> Map.update(c, key, true, &(!&1)) end)}
end
