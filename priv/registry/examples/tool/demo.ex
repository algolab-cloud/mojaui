defmodule MojaUI.Examples.Tool.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Button
  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Message
  import MojaUI.Components.Trace

  @last 4

  def title, do: dgettext("examples", "Calls in a conversation")

  def description,
    do:
      dgettext(
        "examples",
        "Each call is a line that runs, ends or fails, and opens to its result."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, step: @last)}

  @impl true
  def update(%{step: step}, socket), do: {:ok, go(socket, step)}
  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  @impl true
  def handle_event("replay", _params, %{assigns: %{step: @last}} = socket),
    do: {:noreply, go(socket, 1)}

  def handle_event("replay", _params, socket), do: {:noreply, socket}

  defp go(socket, step) do
    if step < @last, do: send_update_after(socket.assigns.myself, [step: step + 1], 1200)
    assign(socket, :step, step)
  end

  defp calls(step) do
    [
      %{
        command: "elixir --version",
        output: "Elixir 1.19.5 (compiled with Erlang/OTP 28)",
        end: "done"
      },
      %{command: "psql --version", output: "psql (PostgreSQL) 18.1", end: "done"},
      %{command: "node --version", output: "command not found: node", end: "error"}
    ]
    |> Enum.with_index(1)
    |> Enum.take(step)
    |> Enum.map(fn {call, n} ->
      Map.merge(call, %{n: n, status: if(n < step, do: call.end, else: "running")})
    end)
  end

  defp title("running", command), do: dgettext("examples", "Running %{command}", command: command)
  defp title("done", command), do: dgettext("examples", "Ran %{command}", command: command)

  defp title("error", command),
    do: dgettext("examples", "%{command} stopped with an error", command: command)

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :calls, calls(assigns.step))

    ~H"""
    <div id={@id} class="flex min-h-88 w-full max-w-md flex-col gap-4">
      <.message align="end">
        <.message_content>
          <.bubble variant="muted">
            <.bubble_content>
              {dgettext("examples", "Is everything here that the project needs?")}
            </.bubble_content>
          </.bubble>
        </.message_content>
      </.message>
      <.trace label={dgettext("examples", "What the assistant did")}>
        <%= for call <- @calls do %>
          <.trace_step
            :if={call.status == "running"}
            icon="terminal"
            title={title(call.status, call.command)}
            status="running"
          />
          <.trace_step
            :if={call.status != "running"}
            id={"#{@id}-call-#{call.n}"}
            icon="terminal"
            title={title(call.status, call.command)}
            status={call.status}
            open={call.status == "error"}
          >
            <.code_block id={"#{@id}-output-#{call.n}"} code={call.output} copy={false} />
          </.trace_step>
        <% end %>
      </.trace>
      <p :if={@step == 4} class="text-sm leading-relaxed">
        {dgettext(
          "examples",
          "Elixir and the database are here. Node is missing, and only the pictures need it."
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
