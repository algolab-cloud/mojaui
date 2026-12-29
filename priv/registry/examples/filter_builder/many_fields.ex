defmodule MojaUI.Examples.FilterBuilder.ManyFields do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FilterBuilder

  @regions ~w(Arusha Dodoma Geita Iringa Kagera Katavi Kigoma Kilimanjaro Lindi Manyara Mara
              Mbeya Morogoro Mtwara Mwanza Njombe Pwani Rukwa Ruvuma Shinyanga Simiyu Singida
              Songwe Tabora Tanga)

  @impl true
  def title, do: dgettext("examples", "Many fields and options")

  @impl true
  def description,
    do: dgettext("examples", "A long list of fields or options gets a search field of its own.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, filter: %{})}

  @impl true
  def handle_event("filter", params, socket),
    do: {:noreply, assign(socket, filter: cast(params, fields()))}

  defp fields do
    [
      %{id: "region", label: dgettext("examples", "Region"), type: "select", options: @regions},
      %{id: "name", label: dgettext("examples", "Name"), type: "text"},
      %{id: "phone", label: dgettext("examples", "Phone"), type: "text"},
      %{id: "email", label: dgettext("examples", "Email"), type: "text"},
      %{id: "rooms", label: dgettext("examples", "Rooms"), type: "number"},
      %{id: "floor", label: dgettext("examples", "Floor"), type: "number"},
      %{id: "moved_in", label: dgettext("examples", "Moved in"), type: "date"},
      %{id: "moved_out", label: dgettext("examples", "Moved out"), type: "date"},
      %{id: "pets", label: dgettext("examples", "Has pets"), type: "boolean"}
    ]
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, fields: fields())

    ~H"""
    <div id={@id} class="w-full max-w-2xl">
      <.filter_builder
        id="people-filter"
        fields={@fields}
        value={@filter}
        on_change="filter"
        target={@myself}
        label={dgettext("examples", "Filters for people")}
      />
    </div>
    """
  end
end
