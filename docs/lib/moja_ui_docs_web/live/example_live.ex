defmodule MojaUIDocsWeb.ExampleLive do
  @moduledoc """
  One example with no chrome, `/examples/:component/:example`, on
  `bg-background`. The browser tests and embeds use these routes.

    * `?theme=light|dark` forces the theme (the root layout reads `@theme`).
    * `?frame=1` is the blocks gallery's preview: the example fills the window,
      with no padding, border or corners of its own. `?frame=center` puts it in
      the middle instead, for one that is no taller than its form.
    * `?locale=en|sw` sets the language, as on every page.
    * The example is a live component with id `"example"`. When its `tick?/0`
      is true, it gets `tick: n` once a second through `send_update/3`, so a
      test can check that a widget stays open across a server patch.
    * The query string reaches the example as `params` (`send_update/3`), so an
      example with `patch` links can show where it is.
    * One `toaster` (sonner) shows the flash and `moja:toast` events, as in
      a host's layout.
    * The layout exposes `window.__mojaPushes`, the count of LiveView events
      the page pushed to the server, for no-echo checks.

  The example module is found from the URL alone (`MojaUIDocs.Examples.module_for/2`);
  an unknown one is a 404.
  """
  use MojaUIDocsWeb, :live_view

  # The blocks that draw the page beside a sidebar, and so its `<main>`.
  @with_main ~w(sidebar_simple sidebar_topbar)

  @impl true
  def mount(%{"component" => component, "example" => example} = params, _session, socket) do
    module =
      MojaUIDocs.Examples.module_for(component, example) ||
        raise(MojaUIDocs.NotFoundError, "no example #{component}/#{example}")

    tick? = module.tick?()
    if tick? and connected?(socket), do: :timer.send_interval(1000, self(), :tick)

    {:ok,
     socket
     |> assign(:module, module)
     |> assign(:theme, theme(params["theme"]))
     |> assign(:frame, params["frame"])
     |> assign(:tag, if(own_main?(component, example), do: "div", else: "main"))
     |> assign(:page_title, module.title())
     |> assign(:tick, 0)
     |> assign(:this_page, "/examples/#{component}/#{example}")
     |> assign(:next_page, next_page(component, example))
     |> assign(:query, %{}), layout: false}
  end

  # The page beside a sidebar is a `<main>` itself, and a page may hold only one.
  defp own_main?(component, example) do
    entry = MojaUIDocs.Registry.get(component) || %{}

    (MojaUIDocs.Examples.source(component, example) || "") =~ "<.sidebar_inset" or
      (entry["block"] == true and
         Enum.any?([component | entry["depends_on"] || []], &(&1 in @with_main)))
  end

  defp frame_class("1"),
    do:
      "*:min-h-svh *:rounded-none! *:border-0! [&>:not(.transform-gpu)>*]:min-h-svh! " <>
        "[&>.transform-gpu]:h-svh!"

  defp frame_class("center"), do: "flex min-h-svh items-center p-6"
  defp frame_class(_), do: "p-6"

  # Where an example's "next page" is: another example, in the same live session.
  defp next_page(component, example) do
    last = List.last(MojaUIDocs.Examples.for_component(component))
    "/examples/#{component}/#{if last, do: last.name, else: example}"
  end

  defp theme(t) when t in ["light", "dark"], do: t
  defp theme(_), do: nil

  # An example may patch its own URL (`?page=2`). `query` is handed to the
  # example as an assign; the URL is the example's state. The params also reach
  # the example through `send_update/3`, so an example with `patch` links can
  # show where it is.
  @impl true
  def handle_params(params, uri, socket) do
    send_update(socket.assigns.module, id: "example", params: params)
    {:noreply, assign(socket, :query, URI.decode_query(URI.parse(uri).query || ""))}
  end

  @impl true
  def handle_info(:tick, socket) do
    tick = socket.assigns.tick + 1
    send_update(socket.assigns.module, id: "example", tick: tick)
    {:noreply, assign(socket, :tick, tick)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <.dynamic_tag
      tag_name={@tag}
      id="example-root"
      class={frame_class(@frame)}
    >
      <.live_component
        module={@module}
        id="example"
        query={@query}
        this_page={@this_page}
        next_page={@next_page}
      />
    </.dynamic_tag>
    <MojaUI.Components.Sonner.toaster id="toaster" flash={@flash} />
    """
  end
end
