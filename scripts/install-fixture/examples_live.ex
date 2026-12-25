defmodule SliceAppWeb.ExamplesLive do
  # Added by scripts/install-check.sh --all: every example of the registry,
  # copied into the fresh app and pointed at the components installed there, at
  # /examples/:component/:example?theme=&locale=, the URLs of the docs app. The
  # docs app's browser tests therefore run against the installed components too.
  use SliceAppWeb, :live_view

  @modules Map.new(
             Path.wildcard(Path.join(__DIR__, "../examples/*/*.ex")),
             fn path ->
               example = Path.basename(path, ".ex")
               component = path |> Path.dirname() |> Path.basename()

               {{component, example},
                Module.concat([
                  SliceAppWeb.Examples,
                  Macro.camelize(component),
                  Macro.camelize(example)
                ])}
             end
           )

  @impl true
  def mount(%{"component" => component, "example" => example} = params, _session, socket) do
    locale = if params["locale"] == "sw", do: "sw", else: "en"
    Gettext.put_locale(SliceAppWeb.Gettext, locale)
    module = Map.fetch!(@modules, {component, example})
    if module.tick?() and connected?(socket), do: :timer.send_interval(1000, self(), :tick)

    {:ok,
     assign(socket,
       module: module,
       locale: locale,
       theme: if(params["theme"] in ~w(light dark), do: params["theme"]),
       page_title: module.title(),
       tick: 0,
       # The two paths the docs app gives an example that navigates.
       this_page: "/examples/#{component}/#{example}",
       next_page: "/examples/#{component}/#{last_of(component)}",
       query: %{}
     ), layout: false}
  end

  defp last_of(component) do
    Enum.max(for {{^component, example}, _module} <- @modules, do: example)
  end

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
    <main id="example-root" class="p-6">
      <.live_component
        module={@module}
        id="example"
        query={@query}
        this_page={@this_page}
        next_page={@next_page}
      />
    </main>
    <.toaster id="toaster" flash={@flash} />
    """
  end
end
