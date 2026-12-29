defmodule MojaUI.Examples.ColorPicker.ServerValue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.ColorPicker

  @white "#ffffff"

  @impl true
  def title, do: dgettext("examples", "Value set by the server")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "This server refuses a colour that white text cannot be read on: the picker goes back."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, value: "#1d5c8a", answers: 0)}

  @impl true
  def handle_event("change", %{"brand" => value}, socket) do
    socket = update(socket, :answers, &(&1 + 1))

    if valid?(value) and contrast(value, @white) >= 4.5,
      do: {:noreply, assign(socket, value: value)},
      else: {:noreply, socket}
  end

  def handle_event("set", %{"to" => value}, socket),
    do: {:noreply, assign(socket, value: value)}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, green: "#1e6b3a")

    ~H"""
    <div id={@id} class="grid gap-4">
      <form id={"#{@id}-form"} phx-change="change" phx-target={@myself}>
        <.color_picker
          id="brand-colour"
          name="brand"
          value={@value}
          variant="inline"
          formats={[]}
          data-moja-controlled
          label={dgettext("examples", "Colour of the brand")}
        />
      </form>
      <div class="flex items-center gap-3">
        <.button
          variant="outline"
          size="sm"
          phx-click="set"
          phx-value-to={@green}
          phx-target={@myself}
        >
          {dgettext("examples", "Set green")}
        </.button>
        <p class="text-sm text-muted-foreground">
          {dgettext("examples", "On the server:")}
          <code id={"#{@id}-kept"} class="text-foreground">{@value}</code>
          <span id={"#{@id}-answers"} class="sr-only">{@answers}</span>
        </p>
      </div>
    </div>
    """
  end
end
