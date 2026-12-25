defmodule MojaUI.Examples.Toolbar.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Select
  import MojaUI.Components.Toolbar
  import MojaUI.Components.Segmented

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Search, filter and actions")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Search, a filter, a time range and an action above a list.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, q: "", status: nil, range: "7")}

  @impl true
  def handle_event("filter", params, socket) do
    {:noreply,
     assign(socket,
       q: get_in(params, ["filters", "q"]) || "",
       status: blank(get_in(params, ["filters", "status"]))
     )}
  end

  def handle_event("clear", _params, socket), do: {:noreply, assign(socket, q: "", status: nil)}
  def handle_event("range", %{"value" => v}, socket), do: {:noreply, assign(socket, :range, v)}

  defp blank(""), do: nil
  defp blank(v), do: v

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        form: to_form(%{}, as: :filters),
        statuses: [
          {dgettext("examples", "Paid"), "paid"},
          {dgettext("examples", "Overdue"), "overdue"}
        ],
        ranges: [
          %{value: "7", label: dgettext("examples", "7D")},
          %{value: "30", label: dgettext("examples", "30D")}
        ]
      )

    ~H"""
    <div id={@id} class="p-6">
      <.toolbar
        for={@form}
        id="basic-toolbar"
        phx-change="filter"
        phx-target={@myself}
        active={@q != "" or @status != nil}
        on_clear="clear"
        target={@myself}
      >
        <.toolbar_search
          id="basic-q"
          name="filters[q]"
          value={@q}
          label={dgettext("examples", "Search invoices")}
          placeholder={dgettext("examples", "Search invoices")}
          on_clear="clear"
          target={@myself}
          phx-debounce="100"
        />
        <div class="w-44">
          <.select
            id="basic-status"
            name="filters[status]"
            value={@status}
            label={dgettext("examples", "Status")}
            placeholder={dgettext("examples", "All statuses")}
            options={@statuses}
          />
        </div>
        <:range>
          <.range_buttons
            label={dgettext("examples", "Range")}
            items={@ranges}
            value={@range}
            on_change="range"
            target={@myself}
          />
        </:range>
        <:actions>
          <.button variant="outline" type="button">{dgettext("examples", "Export")}</.button>
        </:actions>
      </.toolbar>
    </div>
    """
  end
end
