defmodule MojaUI.Examples.SignaturePad.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignaturePad

  @impl true
  def title, do: dgettext("examples", "Basic")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "Sign with a finger, a pen or the mouse, or type your name. The box below shows what the server got."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, value: "", typed: "")}

  @impl true
  def handle_event("signed", %{"value" => value, "typed" => typed}, socket),
    do: {:noreply, assign(socket, value: value, typed: typed)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-6">
      <.signature_pad id="agreement" on_change="signed" target={@myself} />
      <div id={"#{@id}-kept"} class="flex min-h-20 items-center gap-4 text-sm">
        <span class="text-muted-foreground">{dgettext("examples", "On the server:")}</span>
        <.signature value={@value} typed={@typed} class="w-40" />
      </div>
    </div>
    """
  end
end
