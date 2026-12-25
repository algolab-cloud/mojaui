defmodule MojaUI.Examples.Segmented.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Segmented

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Links and buttons")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Tabs drawn as one control, with the choice held by the server.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)
    query = socket.assigns[:query] || %{}
    view = if query["view"] in ~w(all missed), do: query["view"], else: "all"
    {:ok, assign(socket, query: query, view: view, mode: socket.assigns[:mode] || "day")}
  end

  @impl true
  def handle_event("mode", %{"value" => v}, socket), do: {:noreply, assign(socket, :mode, v)}

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        links:
          for {v, l} <- [
                {"all", dgettext("examples", "All")},
                {"missed", dgettext("examples", "Missed")}
              ] do
            %{
              value: v,
              label: l,
              patch:
                "?" <>
                  URI.encode_query(Map.put(Map.take(assigns.query, ~w(theme locale)), "view", v))
            }
          end,
        buttons: [
          %{value: "day", label: dgettext("examples", "Day")},
          %{value: "week", label: dgettext("examples", "Week")}
        ]
      )

    ~H"""
    <div id={@id} class="flex flex-col items-start gap-6 p-6">
      <.segmented_tabs
        id="seg-links"
        label={dgettext("examples", "Calls")}
        items={@links}
        value={@view}
      />
      <p id="seg-view" class="text-sm text-muted-foreground">{@view}</p>
      <.segmented_tabs
        id="seg-buttons"
        label={dgettext("examples", "View period")}
        items={@buttons}
        value={@mode}
        on_change="mode"
        target={@myself}
      />
      <p id="seg-mode" class="text-sm text-muted-foreground">{@mode}</p>
    </div>
    """
  end
end
