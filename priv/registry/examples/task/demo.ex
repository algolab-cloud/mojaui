defmodule MojaUI.Examples.Task.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.Trace

  @last 3

  def title, do: dgettext("examples", "Work as it happens")

  def description,
    do: dgettext("examples", "A step is added when it begins, and holds the files it touched.")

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
    if step < @last, do: send_update_after(socket.assigns.myself, [step: step + 1], 1500)
    assign(socket, :step, step)
  end

  defp steps(step) do
    [
      {dgettext("examples", "Looked for the invoice page"),
       dgettext("examples", "Looking for the invoice page"), ~w(invoice_live.ex invoice_pdf.ex)},
      {dgettext("examples", "Put the tax on its own line"),
       dgettext("examples", "Putting the tax on its own line"), ~w(invoice_live.ex)}
    ]
    |> Enum.with_index(1)
    |> Enum.take(step)
    |> Enum.map(fn {{done, doing, files}, n} ->
      if n < step,
        do: %{n: n, title: done, status: "done", files: files},
        else: %{n: n, title: doing, status: "running", files: files}
    end)
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :steps, steps(assigns.step))

    ~H"""
    <div id={@id} class="flex min-h-64 w-full max-w-md flex-col gap-4">
      <.trace label={dgettext("examples", "What the assistant did")}>
        <.trace_step
          :for={step <- @steps}
          id={"#{@id}-step-#{step.n}"}
          title={step.title}
          status={step.status}
          open={step.n == 1}
        >
          <ul class="flex flex-wrap gap-1.5">
            <li :for={file <- step.files}>
              <.badge variant="secondary" class="font-mono font-normal">{file}</.badge>
            </li>
          </ul>
        </.trace_step>
      </.trace>
      <p :if={@step == 3} class="text-sm leading-relaxed">
        {dgettext(
          "examples",
          "The invoice now shows the tax on a line of its own, on the page and in the PDF."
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
