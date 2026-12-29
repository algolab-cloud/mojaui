defmodule MojaUI.Examples.Sortable.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sortable

  def title, do: dgettext("examples", "Put the steps in order")

  def description,
    do:
      dgettext(
        "examples",
        "Drag a grip, or press Space on it and use the arrow keys. The server keeps the order."
      )

  @impl true
  def update(assigns, socket),
    do: {:ok, socket |> assign(assigns) |> assign_new(:steps, &steps/0)}

  @impl true
  def handle_event("reorder", params, socket),
    do: {:noreply, update(socket, :steps, &reorder(&1, params))}

  defp steps do
    [
      %{
        id: "welcome",
        name: dgettext("examples", "Welcome message"),
        note: dgettext("examples", "Sent at once")
      },
      %{
        id: "papers",
        name: dgettext("examples", "Ask for the papers"),
        note: dgettext("examples", "After one day")
      },
      %{
        id: "call",
        name: dgettext("examples", "Call the customer"),
        note: dgettext("examples", "After three days")
      },
      %{
        id: "contract",
        name: dgettext("examples", "Send the contract"),
        note: dgettext("examples", "When the papers are in")
      }
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="mx-auto w-full max-w-md">
      <.sortable
        id="steps"
        label={dgettext("examples", "Steps")}
        on_change="reorder"
        target={@myself}
      >
        <:item :for={step <- @steps} value={step.id} label={step.name}>
          <p class="truncate font-medium">{step.name}</p>
          <p class="truncate text-xs text-muted-foreground">{step.note}</p>
        </:item>
      </.sortable>
    </div>
    """
  end
end
