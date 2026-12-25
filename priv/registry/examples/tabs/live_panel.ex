defmodule MojaUI.Examples.Tabs.LivePanel do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tabs
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Panels the server updates")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A panel that keeps updating from the server.")

  # Each tick the server changes the text in the panel, while the person types
  # in the form inside it; validation patches it too.
  @impl MojaUIDocs.Example
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, params: %{"note" => ""}, errors: %{})}

  @impl true
  def handle_event("validate", %{"note" => params}, socket) do
    {:noreply, assign(socket, params: params, errors: validate(params))}
  end

  defp validate(%{"note" => note}) do
    if String.length(String.trim(note)) in 1..2,
      do: %{"note" => dgettext("examples", "A note needs at least 3 characters.")},
      else: %{}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.tabs id="tabs-live" value="notes">
        <.tabs_list for="tabs-live" variant="line" label={dgettext("examples", "Call")}>
          <.tabs_trigger for="tabs-live" value="notes">{dgettext("examples", "Notes")}</.tabs_trigger>
          <.tabs_trigger for="tabs-live" value="activity">
            {dgettext("examples", "Activity")}
          </.tabs_trigger>
        </.tabs_list>
        <.tabs_content for="tabs-live" value="notes" class="pt-2" selected>
          <p id="tabs-live-elapsed" class="mb-4 text-sm text-muted-foreground">
            {dgettext("examples", "Call time: %{s} s", s: @tick)}
          </p>
          <form id="tabs-live-form" phx-change="validate" phx-target={@myself}>
            <.field
              :let={c}
              id="tabs-live-note"
              name="note[note]"
              value={@params["note"]}
              label={dgettext("examples", "Note")}
              errors={List.wrap(@errors["note"])}
            >
              <.input {c} autocomplete="off" />
            </.field>
          </form>
        </.tabs_content>
        <.tabs_content for="tabs-live" value="activity" class="pt-2">
          <ul id="tabs-live-rows" class="grid gap-1 text-sm">
            <li :for={n <- rows(@tick)} id={"tabs-live-row-#{n}"}>
              {dgettext("examples", "Update %{n}", n: n)}
            </li>
          </ul>
        </.tabs_content>
      </.tabs>
    </div>
    """
  end

  defp rows(tick), do: Enum.to_list(tick..max(tick - 2, 0)//-1)
end
