defmodule MojaUI.Examples.Popover.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Popover
  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A live form")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A form inside a popover, saved by the server.")

  # The server sends a tick every second, so the form is patched while the
  # person types in it.
  @impl MojaUIDocs.Example
  def tick?, do: true

  @impl true
  def mount(socket) do
    {:ok, assign(socket, tick: 0, open: false, saved: nil, params: %{"name" => ""}, errors: %{})}
  end

  @impl true
  def handle_event("open-change", %{"open" => open}, socket) do
    {:noreply, assign(socket, :open, open)}
  end

  def handle_event("validate", %{"label" => params}, socket) do
    # LiveView marks a field nobody has touched yet with `_unused_`, also when it
    # sends the form back after a lost connection. Its error waits.
    errors = Map.reject(validate(params), fn {field, _} -> params["_unused_" <> field] end)
    {:noreply, assign(socket, params: params, errors: errors)}
  end

  def handle_event("save", %{"label" => params}, socket) do
    case validate(params) do
      errors when errors == %{} ->
        {:noreply, assign(socket, open: false, saved: String.trim(params["name"]), errors: %{})}

      errors ->
        {:noreply, assign(socket, params: params, errors: errors)}
    end
  end

  defp validate(params) do
    if String.length(String.trim(params["name"] || "")) < 2,
      do: %{"name" => dgettext("examples", "A label needs at least 2 characters.")},
      else: %{}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-3">
      <.popover id="popover-form" open={@open} on_open_change="open-change" target={@myself}>
        <.popover_trigger for="popover-form">{dgettext("examples", "Add a label")}</.popover_trigger>
        <.popover_content for="popover-form">
          <form
            id="popover-form-form"
            class="grid gap-4"
            phx-change="validate"
            phx-submit="save"
            phx-target={@myself}
          >
            <.popover_header>
              <.popover_title for="popover-form">{dgettext("examples", "New label")}</.popover_title>
              <.popover_description for="popover-form">
                {dgettext("examples", "The name is checked as you type.")}
              </.popover_description>
            </.popover_header>
            <.field
              :let={c}
              id="popover-form-name"
              name="label[name]"
              value={@params["name"]}
              label={dgettext("examples", "Name")}
              errors={List.wrap(@errors["name"])}
            >
              <.input {c} autocomplete="off" />
            </.field>
            <p id="popover-form-tick" class="text-xs text-muted-foreground">
              {dgettext("examples", "Server updates: %{count}", count: @tick)}
            </p>
            <div class="flex justify-end gap-2">
              <.popover_close for="popover-form">
                <.button variant="outline" size="sm">{dgettext("examples", "Cancel")}</.button>
              </.popover_close>
              <.button type="submit" size="sm">{dgettext("examples", "Save")}</.button>
            </div>
          </form>
        </.popover_content>
      </.popover>
      <p id="popover-form-state" class="text-sm text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server sees the popover open."),
          else: dgettext("examples", "The server sees the popover closed.")}
      </p>
      <p :if={@saved} id="popover-form-saved" class="text-sm">
        {dgettext("examples", "Saved the label %{name}.", name: @saved)}
      </p>
    </div>
    """
  end
end
