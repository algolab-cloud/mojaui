defmodule MojaUI.Examples.Combobox.Filter do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Combobox

  @towns ~w(Arusha Dodoma Iringa Kigoma Mbeya Morogoro Moshi Mwanza Tabora Tanga)

  def title, do: dgettext("examples", "A filter with an All option")

  def description,
    do: dgettext("examples", "A combobox that filters what the page shows.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, town: "")}

  def handle_event("change", %{"town" => town}, socket),
    do: {:noreply, assign(socket, town: town)}

  def handle_event("change", _params, socket), do: {:noreply, socket}
  def handle_event("reset", _params, socket), do: {:noreply, assign(socket, town: "")}

  def render(assigns) do
    assigns = assign(assigns, :towns, Enum.map(@towns, &{&1, String.downcase(&1)}))

    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <form
        id="town-form"
        phx-change="change"
        phx-auto-recover="ignore"
        phx-target={@myself}
        class="grid gap-4"
      >
        <.combobox
          id="filter-town"
          name="town"
          value={@town}
          label={dgettext("examples", "Town")}
          options={[{dgettext("examples", "All towns"), ""} | @towns]}
        />
        <p class="text-sm text-muted-foreground">
          {dgettext("examples", "Chosen on the server:")}
          <span id="filter-chosen" class="font-medium text-foreground">{inspect(@town)}</span>
        </p>
        <.button id="filter-reset" phx-click="reset" phx-target={@myself} variant="outline">
          {dgettext("examples", "Show all")}
        </.button>
      </form>
    </div>
    """
  end
end
