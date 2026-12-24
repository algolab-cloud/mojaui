defmodule MojaUI.Examples.Checkbox.CheckedState do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Checkbox
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "Checked on the server")

  def description,
    do: dgettext("examples", "The server holds the state and reads each change.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, on: true)}

  def handle_event("toggle", params, socket),
    do: {:noreply, assign(socket, :on, params["on"] == "true")}

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid gap-3 p-6">
      <form
        id="checkbox-checked-form"
        phx-change="toggle"
        phx-target={@myself}
        class="flex items-center gap-3"
      >
        <.checkbox id="checkbox-checked" name="on" checked={@on} />
        <.label for="checkbox-checked">
          {dgettext("examples", "Accept calls outside working hours")}
        </.label>
      </form>
      <p role="status" class="text-sm text-muted-foreground">
        {if @on,
          do: dgettext("examples", "The server sees it ticked."),
          else: dgettext("examples", "The server sees it empty.")}
      </p>
    </div>
    """
  end
end
