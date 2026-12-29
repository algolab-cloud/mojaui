defmodule MojaUI.Examples.ColorPicker.Swatches do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ColorPicker

  @impl true
  def title, do: dgettext("examples", "Only given colours")

  @impl true
  def description,
    do: dgettext("examples", "With no parts the swatches stay, each with a name of its own.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, value: "oklch(0.62 0.13 150)")}

  @impl true
  def handle_event("label", %{"value" => value}, socket),
    do: {:noreply, assign(socket, value: value)}

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        swatches: [
          {dgettext("examples", "Coral"), "oklch(0.68 0.17 25)"},
          {dgettext("examples", "Sand"), "oklch(0.8 0.1 85)"},
          {dgettext("examples", "Leaf"), "oklch(0.62 0.13 150)"},
          {dgettext("examples", "Lake"), "oklch(0.6 0.12 235)"},
          {dgettext("examples", "Plum"), "oklch(0.5 0.14 320)"}
        ]
      )

    ~H"""
    <div id={@id} class="grid gap-4">
      <.color_picker
        id="label-colour"
        value={@value}
        variant="inline"
        parts={[]}
        swatches={@swatches}
        class="w-auto"
        label={dgettext("examples", "Colour of the label")}
        on_change="label"
        target={@myself}
      />
      <p class="flex items-center gap-2 text-sm">
        <span class="size-3 rounded-full" style={"background: #{@value}"}></span>
        {dgettext("examples", "Deliveries")}
      </p>
    </div>
    """
  end
end
