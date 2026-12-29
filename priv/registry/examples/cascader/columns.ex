defmodule MojaUI.Examples.Cascader.Columns do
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
  def title, do: dgettext("examples", "Side by side")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The levels stand beside each other. On a phone they come one after the other."
      )

  @impl true
  def render(assigns) do
    assigns = assign(assigns, places: @places)

    ~H"""
    <div id={@id} class="w-full max-w-xs">
      <.cascader
        id="columns"
        value="mikocheni"
        options={@places}
        view="columns"
        show="last"
        levels={[
          dgettext("examples", "Region"),
          dgettext("examples", "District"),
          dgettext("examples", "Ward")
        ]}
        label={dgettext("examples", "Ward")}
      />
    </div>
    """
  end
end
