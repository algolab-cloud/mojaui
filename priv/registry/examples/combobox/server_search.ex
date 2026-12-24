defmodule MojaUI.Examples.Combobox.ServerSearch do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Combobox
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Searched on the server")

  def description,
    do: dgettext("examples", "The server searches while the person types.")

  # The example route sends a tick every second, so browser tests can check
  # that the list stays open across a server patch.
  def tick?, do: true

  @towns [
    "Arusha",
    "Babati",
    "Bagamoyo",
    "Bariadi",
    "Bukoba",
    "Chake",
    "Chato",
    "Dar es Salaam",
    "Dodoma",
    "Geita",
    "Handeni",
    "Ifakara",
    "Iringa",
    "Kahama",
    "Kasulu",
    "Katavi",
    "Kibaha",
    "Kibondo",
    "Kigoma",
    "Kilosa",
    "Kilwa",
    "Kondoa",
    "Korogwe",
    "Lindi",
    "Mafinga",
    "Makambako",
    "Masasi",
    "Mbeya",
    "Mbinga",
    "Morogoro",
    "Moshi",
    "Mpanda",
    "Mtwara",
    "Musoma",
    "Mwanza",
    "Nachingwea",
    "Newala",
    "Njombe",
    "Nzega",
    "Pangani",
    "Same",
    "Shinyanga",
    "Singida",
    "Songea",
    "Sumbawanga",
    "Tabora",
    "Tanga",
    "Tarime",
    "Tunduma",
    "Tunduru",
    "Ujiji",
    "Unguja",
    "Urambo",
    "Usa River",
    "Wete"
  ]

  @doc false
  # Towns whose name contains the query, as combobox items.
  def search(query) do
    q = query |> String.trim() |> String.downcase()

    for town <- @towns, String.contains?(String.downcase(town), q) do
      %{value: town |> String.downcase() |> String.replace(" ", "-"), label: town}
    end
  end

  # A shorter query matches more towns, so this pretend server answers it
  # more slowly: 600 ms for every letter short of five. Typed letter by
  # letter, the replies come back newest first, and the combobox drops the
  # older ones that land after it.
  defp delay(query), do: max(0, 5 - String.length(query)) * 600

  def mount(socket) do
    {:ok,
     assign(socket,
       tick: 0,
       value: nil,
       value_label: nil,
       results: %{seq: 0, items: search("")},
       searches: 0,
       replies: 0,
       changes: 0
     )}
  end

  def update(%{reply: {seq, query}}, socket) do
    {:ok,
     assign(socket,
       results: %{seq: seq, items: search(query)},
       replies: socket.assigns.replies + 1
     )}
  end

  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  def handle_event("search", %{"q" => query, "seq" => seq}, socket) do
    send_update_after(__MODULE__, [id: socket.assigns.id, reply: {seq, query}], delay(query))
    {:noreply, assign(socket, :searches, socket.assigns.searches + 1)}
  end

  # on_change: the user's choice.
  def handle_event("changed", %{"value" => value}, socket) do
    {:noreply,
     assign(socket, value: value, value_label: label(value), changes: socket.assigns.changes + 1)}
  end

  def handle_event("set", %{"town" => value}, socket) do
    value = if value == "", do: nil, else: value
    {:noreply, assign(socket, value: value, value_label: label(value))}
  end

  defp label(nil), do: nil
  defp label(value), do: Enum.find_value(search(""), &(&1.value == value && &1.label))

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col gap-4 p-6">
      <.combobox
        id="search-town"
        name="town"
        value={@value}
        value_label={@value_label}
        items={@results}
        on_search="search"
        on_change="changed"
        target={@myself}
        label={dgettext("examples", "Town")}
        placeholder={dgettext("examples", "Select a town")}
        search_placeholder={dgettext("examples", "Search towns…")}
        class="w-[240px]"
      />
      <div class="flex flex-wrap gap-2">
        <.button
          variant="outline"
          size="sm"
          id="search-set-wete"
          phx-click="set"
          phx-value-town="wete"
          phx-target={@myself}
        >
          {dgettext("examples", "Choose Wete")}
        </.button>
        <.button
          variant="outline"
          size="sm"
          id="search-clear"
          phx-click="set"
          phx-value-town=""
          phx-target={@myself}
        >
          {dgettext("examples", "Clear")}
        </.button>
      </div>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Value on the server:")}
        <span id="search-value" class="font-medium text-foreground">{@value}</span>
        <span id="search-changes" class="sr-only">{@changes}</span>
        <span id="search-searches" class="sr-only">{@searches}</span>
        <span id="search-replies" class="sr-only">{@replies}</span>
        <span id="search-tick" class="sr-only">{@tick}</span>
      </p>
    </div>
    """
  end
end
