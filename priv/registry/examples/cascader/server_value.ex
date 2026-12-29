defmodule MojaUI.Examples.Cascader.ServerValue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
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
  def title, do: dgettext("examples", "Value set by the server")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "This server does not deliver to Arusha: a ward there is refused, and the button goes back."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, value: "upanga", places: @places)}

  @impl true
  def handle_event("change", %{"to" => value}, socket) do
    case path(@places, value) do
      [{"Arusha", _region} | _rest] -> {:noreply, socket}
      _way -> {:noreply, assign(socket, value: value)}
    end
  end

  def handle_event("set", _params, socket), do: {:noreply, assign(socket, value: "igoma")}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-3">
      <form id={"#{@id}-form"} phx-change="change" phx-target={@myself}>
        <.cascader
          id="to"
          name="to"
          value={@value}
          options={@places}
          data-moja-controlled
          label={dgettext("examples", "Deliver to")}
        />
      </form>
      <.button variant="outline" size="sm" class="w-fit" phx-click="set" phx-target={@myself}>
        {dgettext("examples", "Set Igoma")}
      </.button>
    </div>
    """
  end
end
