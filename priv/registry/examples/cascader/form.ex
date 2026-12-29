defmodule MojaUI.Examples.Cascader.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Cascader
  import MojaUI.Components.Field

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
  def title, do: dgettext("examples", "In a form")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The form gets the ward alone. The server finds the way to it."
      )

  @impl true
  def mount(socket) do
    {:ok,
     assign(socket, form: to_form(%{"ward" => ""}, as: "address"), saved: nil, places: @places)}
  end

  @impl true
  def handle_event("change", %{"address" => params}, socket) do
    form = to_form(params, as: "address", errors: errors(params))
    {:noreply, assign(socket, form: form, saved: nil)}
  end

  def handle_event("save", %{"address" => params}, socket) do
    # A submit counts the field as used, so its error shows.
    params = Map.reject(params, fn {key, _value} -> String.starts_with?(key, "_unused_") end)
    way = path(@places, params["ward"])

    {:noreply,
     assign(socket,
       form: to_form(params, as: "address", errors: errors(params)),
       saved: if(way != [], do: way |> Enum.reverse() |> Enum.map_join(", ", &elem(&1, 0)))
     )}
  end

  defp errors(params) do
    if path(@places, params["ward"]) == [], do: [ward: {"can't be blank", []}], else: []
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs">
      <.form
        for={@form}
        id={"#{@id}-form"}
        phx-change="change"
        phx-submit="save"
        phx-target={@myself}
        class="grid gap-6"
      >
        <.field
          :let={c}
          field={@form[:ward]}
          label={dgettext("examples", "Where the house is")}
          description={dgettext("examples", "Region, district and ward.")}
        >
          <.cascader {c} options={@places} clearable />
        </.field>
        <.button type="submit" class="w-fit">{dgettext("examples", "Save")}</.button>
        <p :if={@saved} id={"#{@id}-saved"} role="status" class="text-sm font-medium">{@saved}</p>
      </.form>
    </div>
    """
  end
end
