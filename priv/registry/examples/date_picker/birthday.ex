defmodule MojaUI.Examples.DatePicker.Birthday do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DatePicker

  def title, do: dgettext("examples", "Month and year lists")

  def description,
    do: dgettext("examples", "Month and year lists for dates far back.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, value: nil, changes: 0)}

  def handle_event("changed", %{"born_on" => value}, socket),
    do: {:noreply, socket |> assign(:value, value) |> update(:changes, &(&1 + 1))}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <form id="birthday-lists-form" phx-change="changed" phx-target={@myself}>
        <.date_picker
          id="birthday"
          name="born_on"
          value={@value}
          min="1925-03-10"
          max="2008-10-16"
          caption="dropdown"
          label={dgettext("examples", "Date of birth")}
          class="w-[240px]"
        />
      </form>
      <p id="birthday-changes" class="text-sm text-muted-foreground">{@changes}</p>
    </div>
    """
  end
end
