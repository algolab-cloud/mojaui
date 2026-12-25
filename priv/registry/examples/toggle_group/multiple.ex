defmodule MojaUI.Examples.ToggleGroup.Multiple do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ToggleGroup

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Several at once")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Any number can be pressed.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: ["bold"])}

  # on_change: the pressed values, a list in the buttons' order.
  @impl true
  def handle_event("changed", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :value, value)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4">
      <.toggle_group
        id="toggle-group-multiple"
        type="multiple"
        value={@value}
        on_change="changed"
        target={@myself}
        label={dgettext("examples", "Text formatting")}
      >
        <:item value="bold">{dgettext("examples", "Bold")}</:item>
        <:item value="italic">{dgettext("examples", "Italic")}</:item>
        <:item value="underline">{dgettext("examples", "Underline")}</:item>
      </.toggle_group>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Value on the server:")}
        <span id="toggle-group-multiple-value" class="font-medium text-foreground">
          {Enum.join(@value, ", ")}
        </span>
      </p>
    </div>
    """
  end
end
