defmodule MojaUI.Examples.FilterBuilder.Url do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FilterBuilder

  @impl true
  def title, do: dgettext("examples", "What the server gets")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "Plain data, ready for a query or an address. This server takes three filters at most, so a fourth does not stay."
      )

  @impl true
  def mount(socket) do
    filters = [
      %{"id" => "a", "field" => "city", "operator" => "any_of", "value" => ["dar", "mwanza"]},
      %{"id" => "b", "field" => "rent", "operator" => "between", "value" => ["200000", "500000"]}
    ]

    {:ok, assign(socket, filter: %{"match" => "all", "filters" => filters})}
  end

  @impl true
  def handle_event("filter", params, socket) do
    filter = cast(params, fields())

    if length(filter["filters"]) <= 3,
      do: {:noreply, assign(socket, filter: filter)},
      else: {:noreply, socket}
  end

  defp fields do
    [
      %{
        id: "city",
        label: dgettext("examples", "City"),
        type: "select",
        options: [
          {"Dar es Salaam", "dar"},
          {"Mwanza", "mwanza"},
          {"Arusha", "arusha"},
          {"Dodoma", "dodoma"}
        ]
      },
      %{id: "rent", label: dgettext("examples", "Monthly rent"), type: "number"},
      %{id: "free", label: dgettext("examples", "Free now"), type: "boolean"}
    ]
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, fields: fields())

    ~H"""
    <div id={@id} class="grid w-full max-w-2xl gap-4">
      <.filter_builder
        id="rooms-filter"
        fields={@fields}
        value={@filter}
        on_change="filter"
        target={@myself}
        label={dgettext("examples", "Filters for rooms")}
      />
      <pre
        id={"#{@id}-kept"}
        tabindex="0"
        class="overflow-x-auto rounded-lg bg-muted p-4 text-xs whitespace-pre-wrap"
        phx-no-format
      >{inspect(@filter)}</pre>
    </div>
    """
  end
end
