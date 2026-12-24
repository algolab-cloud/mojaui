defmodule MojaUI.Examples.BarList.Live do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.BarList
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Updated by the server")

  def description,
    do:
      dgettext(
        "examples",
        "Each press adds a call on the server, and the bars move to their new shares."
      )

  def mount(socket), do: {:ok, assign(socket, tick: 0, phone: 18)}

  def handle_event("call", _params, socket), do: {:noreply, update(socket, :phone, &(&1 + 1))}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-xl flex-col gap-4 p-6">
      <.bar_list
        id="bar-list-live"
        title={dgettext("examples", "Calls by channel")}
        items={[
          %{label: dgettext("examples", "Phone"), value: @phone, tone: "chart-1"},
          %{label: dgettext("examples", "App"), value: 12, tone: "chart-2"},
          %{label: dgettext("examples", "Web"), value: 7, tone: "chart-3"}
        ]}
      />
      <.button variant="outline" size="sm" class="self-start" phx-click="call" phx-target={@myself}>
        {dgettext("examples", "Add a phone call")}
      </.button>
    </div>
    """
  end
end
