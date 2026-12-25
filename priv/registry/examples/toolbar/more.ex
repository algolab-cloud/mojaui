defmodule MojaUI.Examples.Toolbar.More do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Input
  import MojaUI.Components.Segmented, only: [range_buttons: 1]
  import MojaUI.Components.Label
  import MojaUI.Components.Toolbar

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "More filters in a window")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Extra filters folded into a More button with their count.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, q: "", owner: "", city: "")}

  @impl true
  def handle_event("filter", %{"filters" => f}, socket) do
    {:noreply, assign(socket, q: f["q"] || "", owner: f["owner"] || "", city: f["city"] || "")}
  end

  def handle_event("clear", _params, socket),
    do: {:noreply, assign(socket, q: "", owner: "", city: "")}

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        form: to_form(%{}, as: :filters),
        more_count: Enum.count([assigns.owner, assigns.city], &(&1 != ""))
      )

    ~H"""
    <div id={@id} class="p-6">
      <.toolbar
        for={@form}
        id="more-toolbar"
        phx-change="filter"
        phx-target={@myself}
        more_count={@more_count}
        active={@more_count > 0 or @q != ""}
        on_clear="clear"
        target={@myself}
      >
        <.toolbar_search
          id="more-q"
          name="filters[q]"
          value={@q}
          label={dgettext("examples", "Search accounts")}
          placeholder={dgettext("examples", "Search accounts")}
        />
        <:range>
          <.range_buttons
            label={dgettext("examples", "Range")}
            items={[
              %{value: "7", label: dgettext("examples", "7D")},
              %{value: "30", label: dgettext("examples", "30D")}
            ]}
            value="7"
          />
        </:range>
        <:actions>
          <.button variant="outline" type="button">{dgettext("examples", "Export")}</.button>
        </:actions>
        <:more>
          <div class="grid gap-2">
            <.label for="more-owner">{dgettext("examples", "Owner")}</.label>
            <.input id="more-owner" name="filters[owner]" value={@owner} />
          </div>
          <div class="grid gap-2">
            <.label for="more-city">{dgettext("examples", "City")}</.label>
            <.input id="more-city" name="filters[city]" value={@city} />
          </div>
        </:more>
      </.toolbar>
    </div>
    """
  end
end
