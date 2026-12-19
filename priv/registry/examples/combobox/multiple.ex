defmodule MojaUI.Examples.Combobox.Multiple do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Combobox

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Several values")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: ["mango"])}

  @impl true
  def handle_event("changed", %{"value" => value}, socket) do
    {:noreply, assign(socket, :value, value || [])}
  end

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns, :fruits, [
        {dgettext("examples", "Apple"), "apple"},
        {dgettext("examples", "Banana"), "banana"},
        {dgettext("examples", "Mango"), "mango"},
        {dgettext("examples", "Orange"), "orange"},
        {dgettext("examples", "Passion fruit"), "passion"},
        {dgettext("examples", "Pineapple"), "pineapple"}
      ])

    ~H"""
    <div id={@id} class="flex flex-col gap-4 p-6">
      <.combobox
        id="multiple-fruit"
        name="fruits"
        multiple
        value={@value}
        on_change="changed"
        target={@myself}
        label={dgettext("examples", "Fruits")}
        placeholder={dgettext("examples", "Select fruits")}
        search_placeholder={dgettext("examples", "Search fruits…")}
        options={@fruits}
        class="w-[280px]"
      />
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Chosen on the server:")}
        <span id="multiple-value" class="font-medium text-foreground">{Enum.join(@value, ", ")}</span>
      </p>
    </div>
    """
  end
end
