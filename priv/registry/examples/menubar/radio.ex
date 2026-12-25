defmodule MojaUI.Examples.Menubar.Radio do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Menubar

  def title, do: dgettext("examples", "Radio items")

  def description,
    do: dgettext("examples", "One choice out of several.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:sort, fn -> "new" end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center">
      <.menubar id={"#{@id}-bar"} label={dgettext("examples", "List options")} class="w-fit">
        <.menubar_menu>
          <.menubar_trigger id={"#{@id}-sort"}>{dgettext("examples", "Sort")}</.menubar_trigger>
          <.menubar_content>
            <.menubar_radio_group name="sort" value={@sort} on_change="sort" target={@myself}>
              <.menubar_radio_item value="new">
                {dgettext("examples", "Newest first")}
              </.menubar_radio_item>
              <.menubar_radio_item value="old">
                {dgettext("examples", "Oldest first")}
              </.menubar_radio_item>
              <.menubar_radio_item value="amount">
                {dgettext("examples", "Largest amount")}
              </.menubar_radio_item>
            </.menubar_radio_group>
          </.menubar_content>
        </.menubar_menu>
      </.menubar>
    </div>
    """
  end

  @impl true
  def handle_event("sort", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :sort, value)}
end
