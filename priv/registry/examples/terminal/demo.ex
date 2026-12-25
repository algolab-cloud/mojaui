defmodule MojaUI.Examples.Terminal.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Trace

  @lines [
    "==> shop",
    "Compiling 24 files (.ex)",
    "Generated shop app",
    "Running ExUnit with seed: 5120, max_cases: 8",
    "",
    "......................",
    "Finished in 0.3 seconds (0.2s async, 0.1s sync)",
    "22 tests, 0 failures"
  ]
  @last length(@lines)

  def title, do: dgettext("examples", "Output as it comes")

  def description,
    do: dgettext("examples", "Each line is added when the command writes it.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, shown: @last)}

  @impl true
  def update(%{shown: shown}, socket), do: {:ok, go(socket, shown)}
  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  @impl true
  def handle_event("run", _params, %{assigns: %{shown: @last}} = socket),
    do: {:noreply, go(socket, 0)}

  def handle_event("run", _params, socket), do: {:noreply, socket}

  defp go(socket, shown) do
    if shown < @last, do: send_update_after(socket.assigns.myself, [shown: shown + 1], 450)
    assign(socket, :shown, shown)
  end

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        done: assigns.shown == @last,
        output: @lines |> Enum.take(assigns.shown) |> Enum.join("\n")
      )

    ~H"""
    <div id={@id} class="flex min-h-88 w-full max-w-lg flex-col gap-4">
      <.trace>
        <.trace_step
          id={"#{@id}-run"}
          icon="terminal"
          status={if @done, do: "done", else: "running"}
          title={
            if @done,
              do: dgettext("examples", "Ran %{command}", command: "mix test"),
              else: dgettext("examples", "Running %{command}", command: "mix test")
          }
          duration={@done && "4 s"}
          open
        >
          <.code_block
            id={"#{@id}-output"}
            title="mix test"
            icon="terminal"
            code={@output}
            streaming={!@done}
            max_lines={8}
          />
        </.trace_step>
      </.trace>
      <.button
        variant="outline"
        size="sm"
        class="mt-auto self-start"
        phx-click="run"
        phx-target={@myself}
      >
        {dgettext("examples", "Run it again")}
      </.button>
    </div>
    """
  end
end
