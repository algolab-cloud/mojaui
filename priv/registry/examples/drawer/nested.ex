defmodule MojaUI.Examples.Drawer.Nested do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Drawer
  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "One inside another")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The first drawer steps back while the second is open. Escape closes one at a time."
      )

  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, name: "Amani")}

  @impl true
  def handle_event("rename", %{"name" => name}, socket),
    do: {:noreply, assign(socket, :name, name)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="p-6">
      <.drawer id="drawer-outer">
        <.drawer_trigger for="drawer-outer" variant="outline">
          {dgettext("examples", "Account")}
        </.drawer_trigger>
        <.drawer_content for="drawer-outer">
          <div class="mx-auto w-full max-w-sm">
            <.drawer_header>
              <.drawer_title for="drawer-outer">{dgettext("examples", "Account")}</.drawer_title>
              <.drawer_description for="drawer-outer">
                {dgettext("examples", "How others see you.")}
              </.drawer_description>
            </.drawer_header>
            <dl class="grid gap-3 p-4 text-sm">
              <div class="flex justify-between gap-4">
                <dt class="text-muted-foreground">{dgettext("examples", "Name")}</dt>
                <dd id="drawer-outer-name">{@name}</dd>
              </div>
              <div class="flex justify-between gap-4">
                <dt class="text-muted-foreground">{dgettext("examples", "Email")}</dt>
                <dd>{"amani@example.com"}</dd>
              </div>
              <div class="flex justify-between gap-4">
                <dt class="text-muted-foreground">{dgettext("examples", "Language")}</dt>
                <dd>{"Kiswahili"}</dd>
              </div>
            </dl>
            <.drawer_footer>
              <.drawer id="drawer-inner">
                <.drawer_trigger for="drawer-inner">
                  {dgettext("examples", "Change the name")}
                </.drawer_trigger>
                <.drawer_content for="drawer-inner">
                  <div class="mx-auto w-full max-w-sm">
                    <.drawer_header>
                      <.drawer_title for="drawer-inner">
                        {dgettext("examples", "Change the name")}
                      </.drawer_title>
                    </.drawer_header>
                    <form
                      id="drawer-inner-form"
                      phx-change="rename"
                      phx-submit="rename"
                      phx-target={@myself}
                      class="p-4"
                    >
                      <.field
                        :let={c}
                        id="drawer-inner-name"
                        name="name"
                        value={@name}
                        label={dgettext("examples", "Name")}
                      >
                        <.input {c} autocomplete="off" />
                      </.field>
                    </form>
                    <.drawer_footer>
                      <.drawer_close for="drawer-inner">
                        <.button class="w-full">{dgettext("examples", "Close")}</.button>
                      </.drawer_close>
                    </.drawer_footer>
                  </div>
                </.drawer_content>
              </.drawer>
              <.drawer_close for="drawer-outer">
                <.button variant="outline" class="w-full">{dgettext("examples", "Close")}</.button>
              </.drawer_close>
            </.drawer_footer>
          </div>
        </.drawer_content>
      </.drawer>
    </div>
    """
  end
end
