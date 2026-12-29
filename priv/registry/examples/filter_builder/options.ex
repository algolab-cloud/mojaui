defmodule MojaUI.Examples.FilterBuilder.Options do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FilterBuilder

  @impl true
  def title, do: dgettext("examples", "Small, plain and disabled")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "Smaller chips, a button text of your own, no choice between all and any, and one that is disabled."
      )

  @impl true
  def mount(socket) do
    filters = [
      %{"field" => "task", "operator" => "contains", "value" => "roof"},
      %{"field" => "done", "operator" => "is", "value" => "false"}
    ]

    {:ok, assign(socket, filter: %{"filters" => filters})}
  end

  @impl true
  def handle_event("filter", params, socket),
    do: {:noreply, assign(socket, filter: cast(params, fields()))}

  defp fields do
    [
      %{id: "task", label: dgettext("examples", "Task"), type: "text", operators: ["contains"]},
      %{id: "done", label: dgettext("examples", "Finished"), type: "boolean"}
    ]
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, fields: fields())

    ~H"""
    <div id={@id} class="grid w-full max-w-2xl gap-6">
      <.filter_builder
        id="tasks-small"
        fields={@fields}
        value={@filter}
        on_change="filter"
        target={@myself}
        size="sm"
        match={false}
        clearable={false}
        add_text={dgettext("examples", "Narrow down")}
        label={dgettext("examples", "Small")}
      />
      <.filter_builder
        id="tasks-off"
        fields={@fields}
        value={@filter}
        on_change="filter"
        target={@myself}
        disabled
        label={dgettext("examples", "Disabled")}
      />
    </div>
    """
  end
end
