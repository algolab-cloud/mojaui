defmodule MojaUIDocs.Static.Page do
  @moduledoc """
  A page of the static site in the browser. The HTML that the export wrote stays as it is, and
  the parts of it that need a server (live components with events) are alive: they are
  rendered here, by their own code, in the places where they stood.

  A page that handles events itself (the theme builder, the charts) is not made of parts: its
  own LiveView runs.
  """
  use Phoenix.LiveView

  alias MojaUIDocs.Static.Browser
  alias Phoenix.LiveView.Rendered

  @impl true
  def mount(_params, _session, socket) do
    page = Browser.page()

    if Enum.any?(page.parts, &ticks?/1), do: :timer.send_interval(1000, self(), :tick)
    socket = assign(socket, statics: page.statics, parts: page.parts, query: %{}, tick: 0)
    socket = if page.title, do: assign(socket, :page_title, page.title), else: socket
    {:ok, socket}
  end

  # As `ExampleLive`: the page of one example ticks, a page of the documentation does not.
  defp ticks?(%{module: module, id: "example"}),
    do: function_exported?(module, :tick?, 0) and module.tick?()

  defp ticks?(_), do: false

  # The page's query is an assign of its examples, as `ComponentLive` and `ExampleLive` pass it.
  @impl true
  def handle_params(params, uri, socket) do
    query = URI.decode_query(URI.parse(uri).query || "")

    for %{module: module, id: "example"} <- socket.assigns.parts,
        do: send_update(module, id: "example", params: params)

    {:noreply, assign(socket, :query, query)}
  end

  @impl true
  def handle_info(:tick, socket) do
    tick = socket.assigns.tick + 1

    for %{module: module, id: id} = part <- socket.assigns.parts,
        ticks?(part),
        do: send_update(module, id: id, tick: tick)

    {:noreply, assign(socket, :tick, tick)}
  end

  @impl true
  def render(assigns) do
    %{statics: statics, parts: parts, query: query, flash: flash} = assigns
    # As a template does: what nothing has changed in is not sent again.
    changed = fn part ->
      key = if part == :toaster, do: :flash, else: :query
      assigns.__changed__ == nil or is_map_key(assigns.__changed__, key)
    end

    %Rendered{
      static: statics,
      dynamic: fn track? ->
        for part <- parts, do: if(not track? or changed.(part), do: part(part, query, flash))
      end,
      fingerprint: 1,
      root: false,
      caller: :not_available
    }
  end

  defp part(:toaster, _query, flash), do: Browser.toaster(%{flash: flash, __changed__: nil})

  defp part(%{module: module, id: id, assigns: assigns}, query, _flash) do
    assigns = if is_map_key(assigns, :query), do: %{assigns | query: query}, else: assigns
    live_component(Map.merge(assigns, %{module: module, id: id}))
  end
end
