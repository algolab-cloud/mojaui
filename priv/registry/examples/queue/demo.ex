defmodule MojaUI.Examples.Queue.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "To do and done")

  def description,
    do: dgettext("examples", "Two lists that fold. What is finished moves to the second.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, done: 2)}

  @impl true
  def handle_event("finish", _params, socket),
    do: {:noreply, update(socket, :done, &min(&1 + 1, length(items())))}

  def handle_event("reset", _params, socket), do: {:noreply, assign(socket, done: 2)}

  defp items do
    [
      {dgettext("examples", "Read the new price list"), nil},
      {dgettext("examples", "Find the prices that changed"), nil},
      {dgettext("examples", "Correct the shelf labels"),
       dgettext("examples", "19 labels, all in the first two rows.")},
      {dgettext("examples", "Tell the shop floor"), nil},
      {dgettext("examples", "Check the tills"),
       dgettext("examples", "Sell one item of each new price as a test.")}
    ]
  end

  attr :id, :string, required: true
  attr :items, :list, required: true
  attr :status, :string, required: true

  defp entries(assigns) do
    ~H"""
    <.trace>
      <%= for {{title, note}, i} <- @items do %>
        <.trace_step :if={note} id={"#{@id}-#{i}"} title={title} status={@status}>{note}</.trace_step>
        <.trace_step :if={!note} title={title} status={@status} />
      <% end %>
    </.trace>
    """
  end

  @impl true
  def render(assigns) do
    {done, todo} = items() |> Enum.with_index() |> Enum.split(assigns.done)
    assigns = assign(assigns, finished: done, todo: todo)

    ~H"""
    <div id={@id} class="flex min-h-64 w-full max-w-md flex-col gap-4">
      <.trace label={dgettext("examples", "The assistant's list")}>
        <.trace_step
          :if={@todo != []}
          id={"#{@id}-todo"}
          icon="scroll-text"
          status="pending"
          title={dgettext("examples", "To do")}
          duration={to_string(length(@todo))}
          open
        >
          <.entries id={"#{@id}-item"} items={@todo} status="pending" />
        </.trace_step>
        <.trace_step
          id={"#{@id}-done"}
          icon="list-checks"
          title={dgettext("examples", "Done")}
          duration={to_string(length(@finished))}
        >
          <.entries id={"#{@id}-item"} items={@finished} status="done" />
        </.trace_step>
      </.trace>
      <.button
        variant="outline"
        size="sm"
        class="mt-auto self-start"
        phx-click={if @todo == [], do: "reset", else: "finish"}
        phx-target={@myself}
      >
        {if @todo == [],
          do: dgettext("examples", "Start over"),
          else: dgettext("examples", "Finish the next one")}
      </.button>
    </div>
    """
  end
end
