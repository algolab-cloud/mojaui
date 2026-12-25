defmodule MojaUI.Examples.ChainOfThought.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Button
  import MojaUI.Components.Message
  import MojaUI.Components.Trace

  @last 4

  def title, do: dgettext("examples", "Steps behind an answer")

  def description,
    do: dgettext("examples", "One line sums up the work. Open it for the steps, one by one.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, step: @last)}

  @impl true
  def update(%{step: step}, socket), do: {:ok, go(socket, step)}
  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  @impl true
  def handle_event("replay", _params, %{assigns: %{step: @last}} = socket),
    do: {:noreply, go(socket, 1)}

  def handle_event("replay", _params, socket), do: {:noreply, socket}

  # Your own assistant sends these; here a timer does.
  defp go(socket, step) do
    if step < @last, do: send_update_after(socket.assigns.myself, [step: step + 1], 1200)
    assign(socket, :step, step)
  end

  defp steps do
    [
      dgettext("examples", "Read 48 delivery notes"),
      dgettext("examples", "Compared the routes of both vans"),
      dgettext("examples", "Checked when the vans were loaded")
    ]
  end

  defp status(step, n) when n < step, do: "done"
  defp status(step, step), do: "running"
  defp status(_step, _n), do: "pending"

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex min-h-80 w-full max-w-md flex-col gap-4">
      <.message align="end">
        <.message_content>
          <.bubble variant="muted">
            <.bubble_content>
              {dgettext("examples", "Why are the Tuesday deliveries late?")}
            </.bubble_content>
          </.bubble>
        </.message_content>
      </.message>

      <.trace label={dgettext("examples", "What the assistant did")}>
        <.trace_step
          id={"#{@id}-work"}
          status={if @step == 4, do: "done", else: "running"}
          title={
            if @step == 4,
              do: dgettext("examples", "Looked into it in 3 steps"),
              else: dgettext("examples", "Looking into it")
          }
        >
          <.trace>
            <.trace_step
              :for={{title, n} <- Enum.with_index(steps(), 1)}
              title={title}
              status={status(@step, n)}
            />
          </.trace>
        </.trace_step>
      </.trace>

      <p :if={@step == 4} class="text-sm leading-relaxed">
        {dgettext(
          "examples",
          "The second van waits an hour to be loaded, because both are packed by the same person. Pack it on Monday evening and the round starts on time."
        )}
      </p>
      <.button
        variant="outline"
        size="sm"
        class="mt-auto self-start"
        phx-click="replay"
        phx-target={@myself}
      >
        {dgettext("examples", "Play again")}
      </.button>
    </div>
    """
  end
end
