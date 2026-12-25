defmodule MojaUI.Examples.Combobox.Typed do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Combobox
  import MojaUI.Components.Field
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Typed into directly")

  def description,
    do: dgettext("examples", "The text field is on the page, with an icon before it.")

  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0, value: "arusha")}

  def handle_event("changed", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :value, value)}

  def handle_event("home", _params, socket), do: {:noreply, assign(socket, :value, "mwanza")}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-xs flex-col items-start gap-4 p-6" data-tick={@tick}>
      <.field :let={c} id="typed-town" name="town" label={dgettext("examples", "Town")}>
        <.combobox
          {c}
          variant="input"
          clearable
          value={@value}
          on_change="changed"
          target={@myself}
          placeholder={dgettext("examples", "Choose a town")}
          options={[
            {"Arusha", "arusha"},
            {"Dar es Salaam", "dar"},
            {"Dodoma", "dodoma"},
            {"Mbeya", "mbeya"},
            {"Morogoro", "morogoro"},
            {"Mwanza", "mwanza"},
            {"Tanga", "tanga"}
          ]}
        >
          <:leading><.icon name="search" class="size-4 text-muted-foreground" /></:leading>
        </.combobox>
      </.field>
      <.button id="typed-town-home" variant="outline" size="sm" phx-click="home" phx-target={@myself}>
        {dgettext("examples", "Choose Mwanza")}
      </.button>
      <span id="typed-town-value" class="sr-only">{@value || "-"}</span>
    </div>
    """
  end
end
