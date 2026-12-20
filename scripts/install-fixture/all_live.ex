defmodule SliceAppWeb.AllLive do
  # The page scripts/install-check.sh --all adds to the fresh app, after
  # `mix moja_ui.add --all`: a toolbar with a "more filters" window above a data
  # table whose rows open. It reads the `use SliceAppWeb.Components.UI` line that
  # `mix moja_ui.init` printed, as a host's page does.
  #
  # `?locale=sw` sets the Gettext locale; `?open=<id>` is what a row's link goes to.
  use SliceAppWeb, :live_view

  alias MojaUI.TableQuery

  @people [
    %{id: 1, name: "Amina", city: "Arusha", calls: 12},
    %{id: 2, name: "Baraka", city: "Dodoma", calls: 7},
    %{id: 3, name: "Chausiku", city: "Arusha", calls: 3},
    %{id: 4, name: "Daudi", city: "Mwanza", calls: 9}
  ]

  @impl true
  def mount(params, _session, socket) do
    if params["locale"] in ~w(en sw),
      do: Gettext.put_locale(SliceAppWeb.Gettext, params["locale"])

    {:ok,
     assign(socket,
       form: to_form(%{}, as: :filters),
       q: "",
       city: "",
       table: TableQuery.new(sort_keys: ~w(name calls)),
       locale: params["locale"],
       opened: nil
     )}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    opened = Enum.find(@people, &(to_string(&1.id) == params["open"]))
    {:noreply, assign(socket, opened: opened)}
  end

  @impl true
  def handle_event("filter", %{"filters" => f}, socket),
    do: {:noreply, assign(socket, q: f["q"] || "", city: f["city"] || "")}

  def handle_event("clear", _params, socket), do: {:noreply, assign(socket, q: "", city: "")}

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  @impl true
  def render(assigns) do
    rows =
      Enum.filter(@people, fn p ->
        String.contains?(String.downcase(p.name), String.downcase(assigns.q)) and
          String.contains?(String.downcase(p.city), String.downcase(assigns.city))
      end)

    assigns =
      assign(assigns,
        rows: rows,
        more_count: if(assigns.city == "", do: 0, else: 1),
        locale_query: if(assigns.locale, do: "&locale=#{assigns.locale}", else: "")
      )

    ~H"""
    <Layouts.app flash={@flash}>
      <div id="all" class="flex flex-col gap-6">
        <h1 class="text-2xl font-semibold tracking-tight">MojaUI all components</h1>
        <.toolbar
          for={@form}
          id="all-toolbar"
          phx-change="filter"
          more_count={@more_count}
          active={@q != "" or @city != ""}
          on_clear="clear"
        >
          <.toolbar_search
            id="all-q"
            name="filters[q]"
            value={@q}
            label="Search people"
            placeholder="Search people"
            on_clear="clear"
            phx-debounce="100"
          />
          <:more>
            <div class="grid gap-2">
              <.label for="all-city">City</.label>
              <.input id="all-city" name="filters[city]" value={@city} />
            </div>
          </:more>
        </.toolbar>
        <.data_table
          id="people"
          label="People"
          rows={@rows}
          query={@table}
          on_sort="sort"
          row_link={&"?open=#{&1.id}#{@locale_query}"}
        >
          <:col :let={p} label="Name" sort_key="name" class="font-medium">{p.name}</:col>
          <:col :let={p} label="City">{p.city}</:col>
          <:col :let={p} label="Calls" sort_key="calls" align="end">{p.calls}</:col>
          <:empty title="Nobody matches" />
        </.data_table>
        <p id="opened-person" role="status" class="text-sm text-muted-foreground">
          {if @opened, do: "Opened #{@opened.name}", else: "No row opened"}
        </p>
      </div>
    </Layouts.app>
    """
  end
end
