defmodule MojaUI.Examples.Plan.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Trace

  @last 5

  def title, do: dgettext("examples", "A plan that is carried out")

  def description,
    do: dgettext("examples", "The title counts what is done; the steps keep their order.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, step: 2, running: false)}

  @impl true
  def update(%{step: step}, socket), do: {:ok, go(socket, step)}
  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  @impl true
  def handle_event("start", _params, socket), do: {:noreply, go(socket, 1)}

  defp go(socket, step) do
    if step < @last, do: send_update_after(socket.assigns.myself, [step: step + 1], 1100)
    assign(socket, step: step, running: step < @last)
  end

  defp steps do
    [
      dgettext("examples", "Copy the customer list"),
      dgettext("examples", "Join the customers that are in it twice"),
      dgettext("examples", "Fill in the missing regions"),
      dgettext("examples", "Send the new list to the team")
    ]
  end

  defp status(step, n, _running) when n < step, do: "done"
  defp status(step, step, true), do: "running"
  defp status(_step, _n, _running), do: "pending"

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-4">
      <.trace>
        <.trace_step
          id={"#{@id}-plan"}
          icon="route"
          status={if @step == 5, do: "done", else: "pending"}
          title={dgettext("examples", "Plan: tidy the customer list")}
          duration={dgettext("examples", "%{done} of %{all}", done: @step - 1, all: 4)}
          open
        >
          <p class="mb-3">
            {dgettext("examples", "The old list stays as it is until the new one has been checked.")}
          </p>
          <.trace>
            <.trace_step
              :for={{title, n} <- Enum.with_index(steps(), 1)}
              title={title}
              status={status(@step, n, @running)}
            />
          </.trace>
        </.trace_step>
      </.trace>
      <.button
        variant="outline"
        size="sm"
        class="self-start"
        phx-click={!@running && "start"}
        phx-target={@myself}
        aria-disabled={@running && "true"}
      >
        {dgettext("examples", "Carry it out")}
      </.button>
      <p role="status" class="sr-only">
        {if @step == 5, do: dgettext("examples", "The plan is done.")}
      </p>
    </div>
    """
  end
end
