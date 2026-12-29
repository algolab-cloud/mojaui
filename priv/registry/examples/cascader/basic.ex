defmodule MojaUI.Examples.Cascader.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Cascader

  @places [
    {"Dar es Salaam", "dar",
     [
       {"Ilala", "ilala",
        [{"Kariakoo", "kariakoo"}, {"Upanga", "upanga"}, {"Gerezani", "gerezani"}]},
       {"Kinondoni", "kinondoni", [{"Mikocheni", "mikocheni"}, {"Msasani", "msasani"}]},
       {"Temeke", "temeke", [{"Chang'ombe", "changombe"}, {"Mbagala", "mbagala"}]}
     ]},
    {"Arusha", "arusha",
     [
       {"Arusha Mjini", "arusha-mjini", [{"Kaloleni", "kaloleni"}, {"Sekei", "sekei"}]},
       {"Karatu", "karatu", [{"Rhotia", "rhotia"}, {"Mang'ola", "mangola"}]}
     ]},
    {"Mwanza", "mwanza",
     [
       {"Ilemela", "ilemela", [{"Kirumba", "kirumba"}, {"Buswelu", "buswelu"}]},
       {"Nyamagana", "nyamagana", [{"Pamba", "pamba"}, {"Igoma", "igoma"}]}
     ]}
  ]

  @impl true
  def title, do: dgettext("examples", "Region, district, ward")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "One level after the other. The search finds a ward without them, and says where it is."
      )

  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, value: nil, places: @places, tick: 0)}

  @impl true
  def handle_event("place", %{"value" => value}, socket),
    do: {:noreply, assign(socket, value: value)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="grid w-full max-w-xs gap-3">
      <.cascader
        id="place"
        value={@value}
        options={@places}
        levels={[
          dgettext("examples", "Region"),
          dgettext("examples", "District"),
          dgettext("examples", "Ward")
        ]}
        placeholder={dgettext("examples", "Choose a ward")}
        label={dgettext("examples", "Ward")}
        on_change="place"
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
