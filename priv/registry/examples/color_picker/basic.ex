defmodule MojaUI.Examples.ColorPicker.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ColorPicker

  @swatches ["#dc4c3e", "#e08a2e", "#3f9a5c", "#2f7fb8", "#6a5acd", "#1f2933"]

  @impl true
  def title, do: dgettext("examples", "Basic")

  @impl true
  def description,
    do: dgettext("examples", "A button with the colour. The panel opens beside it.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, value: "#2f7fb8", swatches: @swatches)}

  @impl true
  def handle_event("colour", %{"value" => value}, socket),
    do: {:noreply, assign(socket, value: value)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4">
      <.color_picker
        id="accent"
        value={@value}
        swatches={@swatches}
        label={dgettext("examples", "Accent colour")}
        on_change="colour"
        target={@myself}
      />
      <.color_picker
        id="small"
        value={@value}
        trigger="swatch"
        size="sm"
        label={dgettext("examples", "The same, as a square")}
        on_change="colour"
        target={@myself}
      />
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "On the server:")}
        <code id={"#{@id}-kept"} class="text-foreground">{@value}</code>
      </p>
    </div>
    """
  end
end
