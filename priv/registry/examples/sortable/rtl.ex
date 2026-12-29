defmodule MojaUI.Examples.Sortable.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sortable

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Grips, depth and the arrow keys turn round.")

  @impl true
  def update(assigns, socket),
    do: {:ok, socket |> assign(assigns) |> assign_new(:steps, &steps/0)}

  @impl true
  def handle_event("reorder", params, socket),
    do: {:noreply, update(socket, :steps, &reorder(&1, params))}

  defp steps do
    [
      %{
        depth: 0,
        id: "welcome",
        name: dgettext("examples", "Welcome message"),
        note: dgettext("examples", "Sent at once")
      },
      %{
        depth: 0,
        id: "papers",
        name: dgettext("examples", "Ask for the papers"),
        note: dgettext("examples", "After one day")
      },
      %{
        depth: 0,
        id: "call",
        name: dgettext("examples", "Call the customer"),
        note: dgettext("examples", "After three days")
      },
      %{
        depth: 0,
        id: "contract",
        name: dgettext("examples", "Send the contract"),
        note: dgettext("examples", "When the papers are in")
      }
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="mx-auto w-full max-w-md">
      <.sortable
        id="steps-rtl"
        label={dgettext("examples", "Steps")}
        max_depth={1}
        on_change="reorder"
        target={@myself}
      >
        <:item :for={step <- @steps} value={step.id} label={step.name} depth={step.depth}>
          <p class="truncate font-medium">{step.name}</p>
          <p class="truncate text-xs text-muted-foreground">{step.note}</p>
        </:item>
      </.sortable>
    </div>
    """
  end
end
