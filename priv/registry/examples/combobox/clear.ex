defmodule MojaUI.Examples.Combobox.Clear do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Combobox

  def title, do: dgettext("examples", "Clear button")

  def description,
    do: dgettext("examples", "A cross removes the choice, and the focus stays on the button.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, value: "monthly")}

  def handle_event("changed", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :value, value)}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col gap-4 p-6">
      <.combobox
        id="clear-interval"
        name="interval"
        clearable
        value={@value}
        on_change="changed"
        target={@myself}
        label={dgettext("examples", "Repeat")}
        placeholder={dgettext("examples", "Does not repeat")}
        options={[
          {dgettext("examples", "Every day"), "daily"},
          {dgettext("examples", "Every week"), "weekly"},
          {dgettext("examples", "Every month"), "monthly"},
          {dgettext("examples", "Every year"), "yearly"}
        ]}
        class="w-[240px]"
      />
      <span id="clear-value" class="sr-only">{@value || "-"}</span>
    </div>
    """
  end
end
