defmodule MojaUI.Examples.Drawer.Responsive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Drawer
  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A dialog on a wide screen")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "A dialog in the middle from 768 px up, a drawer from the bottom on a phone."
      )

  @impl true
  def tick?, do: true

  @impl true
  def mount(socket),
    do: {:ok, assign(socket, tick: 0, open: false, name: "Neema", email: "neema@example.com")}

  @impl true
  def handle_event("open", %{"open" => open}, socket),
    do: {:noreply, assign(socket, :open, open)}

  def handle_event("change", params, socket),
    do: {:noreply, assign(socket, name: params["name"], email: params["email"])}

  def handle_event("save", params, socket) do
    {:noreply, assign(socket, name: params["name"], email: params["email"], open: false)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="p-6">
      <.drawer
        id="drawer-responsive"
        desktop="dialog"
        open={@open}
        on_open_change="open"
        target={@myself}
      >
        <.drawer_trigger for="drawer-responsive" variant="outline">
          {dgettext("examples", "Edit profile")}
        </.drawer_trigger>
        <.drawer_content for="drawer-responsive" size="sm" class="max-h-[80vh]">
          <.drawer_header>
            <.drawer_title for="drawer-responsive">
              {dgettext("examples", "Edit profile")}
            </.drawer_title>
            <.drawer_description for="drawer-responsive">
              {dgettext("examples", "Change your details, then save them.")}
            </.drawer_description>
          </.drawer_header>
          <form
            id="drawer-responsive-form"
            phx-change="change"
            phx-submit="save"
            phx-target={@myself}
            class="grid gap-4 overflow-y-auto p-4"
          >
            <.field
              :let={c}
              id="drawer-responsive-name"
              name="name"
              value={@name}
              label={dgettext("examples", "Name")}
            >
              <.input {c} autocomplete="off" />
            </.field>
            <.field
              :let={c}
              id="drawer-responsive-email"
              name="email"
              value={@email}
              label={dgettext("examples", "Email")}
            >
              <.input {c} type="email" autocomplete="off" />
            </.field>
          </form>
          <.drawer_footer>
            <.button type="submit" form="drawer-responsive-form">
              {dgettext("examples", "Save changes")}
            </.button>
            <.drawer_close for="drawer-responsive">
              <.button variant="outline" class="w-full md:order-first md:w-auto">{dgettext(
                "examples",
                "Cancel"
              )}</.button>
            </.drawer_close>
          </.drawer_footer>
        </.drawer_content>
      </.drawer>
    </div>
    """
  end
end
