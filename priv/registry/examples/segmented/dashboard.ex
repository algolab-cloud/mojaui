defmodule MojaUI.Examples.Segmented.Dashboard do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Segmented

  def title, do: dgettext("examples", "Above a figure")

  def description,
    do: dgettext("examples", "The range buttons change the figure the server shows.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:range, fn -> "7" end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.card>
        <.card_header>
          <.card_title>{dgettext("examples", "Calls answered")}</.card_title>
          <.card_action>
            <.range_buttons
              id={"#{@id}-range"}
              label={dgettext("examples", "Period")}
              items={[
                %{value: "7", label: dgettext("examples", "7 days")},
                %{value: "30", label: dgettext("examples", "30 days")}
              ]}
              value={@range}
              on_change="range"
              target={@myself}
            />
          </.card_action>
        </.card_header>
        <.card_content>
          <p class="text-3xl font-semibold tabular-nums" role="status">
            {if @range == "7", do: "214", else: "908"}
          </p>
        </.card_content>
      </.card>
    </div>
    """
  end

  @impl true
  def handle_event("range", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :range, value)}
end
