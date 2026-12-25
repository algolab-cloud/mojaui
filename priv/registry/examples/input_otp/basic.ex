defmodule MojaUI.Examples.InputOtp.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputOtp
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "One-time code")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "Six digits over one real input, so paste and one-time-code autofill work."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, entered: nil, completions: 0)}

  # on_complete: the last slot was filled by the person.
  @impl true
  def handle_event("complete", %{"value" => value}, socket) do
    {:noreply, assign(socket, entered: value, completions: socket.assigns.completions + 1)}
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
          length={6}
          on_complete="complete"
          target={@myself}
        />
      </div>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Full code:")}
        <span id={"#{@id}-entered"} class="font-medium text-foreground">{@entered}</span>
        <span id={"#{@id}-completions"} class="sr-only">{@completions}</span>
      </p>
    </div>
    """
  end
end
