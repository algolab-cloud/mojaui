defmodule MojaUI.Examples.InputOtp.ServerValue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.InputOtp
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Value set by the server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server owns the value and can fill or clear it.")

  # The example route sends a tick every second, so browser tests can check
  # that the typed code stays across a server patch.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: nil, completions: 0)}

  @impl true
  def handle_event("set", %{"code" => code}, socket) do
    {:noreply, assign(socket, :value, if(code == "", do: nil, else: code))}
  end

  # on_complete: only the person's typing sends it, never a value set here.
  def handle_event("complete", %{"value" => value}, socket) do
    {:noreply, assign(socket, value: value, completions: socket.assigns.completions + 1)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col gap-4">
      <div class="grid gap-2">
        <.label for={"#{@id}-code"}>{dgettext("examples", "Verification code")}</.label>
        <.input_otp
          id={"#{@id}-code"}
          name="code"
          value={@value}
          on_complete="complete"
          target={@myself}
        />
      </div>
      <div class="flex flex-wrap gap-2">
        <.button
          variant="outline"
          size="sm"
          id={"#{@id}-set"}
          phx-click="set"
          phx-value-code="123456"
          phx-target={@myself}
        >
          {dgettext("examples", "Fill with 123456")}
        </.button>
        <.button
          variant="outline"
          size="sm"
          id={"#{@id}-clear"}
          phx-click="set"
          phx-value-code=""
          phx-target={@myself}
        >
          {dgettext("examples", "Clear")}
        </.button>
      </div>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Value on the server:")}
        <span id={"#{@id}-value"} class="font-medium text-foreground">{@value}</span>
        <span id={"#{@id}-completions"} class="sr-only">{@completions}</span>
        <span id={"#{@id}-tick"} class="sr-only">{@tick}</span>
      </p>
    </div>
    """
  end
end
