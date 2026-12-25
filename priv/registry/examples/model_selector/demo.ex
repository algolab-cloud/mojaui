defmodule MojaUI.Examples.ModelSelector.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.DropdownMenuExtras
  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup
  import MojaUI.Components.PromptInput

  def title, do: dgettext("examples", "Model and effort")

  def description,
    do: dgettext("examples", "Two menus beside the send button, each with one choice.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, model: "balanced", effort: "medium", sent: nil)}

  @impl true
  def handle_event("model", %{"value" => model}, socket),
    do: {:noreply, assign(socket, model: model)}

  def handle_event("effort", %{"value" => effort}, socket),
    do: {:noreply, assign(socket, effort: effort)}

  def handle_event("ask", _params, socket) do
    %{model: model, effort: effort} = socket.assigns

    sent =
      dgettext("examples", "Sent to %{model}, effort: %{effort}.",
        model: name(models(), model),
        effort: name(efforts(), effort)
      )

    {:noreply, assign(socket, sent: sent)}
  end

  defp models do
    [
      {"quick", dgettext("examples", "Quick"), dgettext("examples", "Short questions")},
      {"balanced", dgettext("examples", "Balanced"), dgettext("examples", "Most work")},
      {"deep", dgettext("examples", "Deep"), dgettext("examples", "Long and hard problems")}
    ]
  end

  defp efforts do
    [
      {"low", dgettext("examples", "Low"), nil},
      {"medium", dgettext("examples", "Medium"), nil},
      {"high", dgettext("examples", "High"), nil}
    ]
  end

  defp name(choices, value) do
    {_, name, _} = List.keyfind(choices, value, 0)
    name
  end

  attr :id, :string, required: true
  attr :label, :string, required: true
  attr :event, :string, required: true
  attr :value, :string, required: true
  attr :choices, :list, required: true
  attr :target, :any, required: true

  defp choice(assigns) do
    ~H"""
    <.dropdown_menu id={@id}>
      <.dropdown_menu_trigger>
        <.input_group_button size="sm">
          <span class="sr-only">{@label}:</span>
          {name(@choices, @value)}
          <.icon name="chevron-down" />
        </.input_group_button>
      </.dropdown_menu_trigger>
      <.dropdown_menu_content align="end" class="w-52">
        <.dropdown_menu_label>{@label}</.dropdown_menu_label>
        <.dropdown_menu_radio_group name={@event} value={@value} on_change={@event} target={@target}>
          <.dropdown_menu_radio_item :for={{value, name, note} <- @choices} value={value}>
            <span class="grid">
              {name}
              <span :if={note} class="text-xs text-muted-foreground">{note}</span>
            </span>
          </.dropdown_menu_radio_item>
        </.dropdown_menu_radio_group>
      </.dropdown_menu_content>
    </.dropdown_menu>
    """
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-lg gap-3">
      <.prompt_input id={"#{@id}-ask"} on_submit="ask" target={@myself}>
        <:tools>
          <div class="ms-auto flex">
            <.choice
              id={"#{@id}-model"}
              label={dgettext("examples", "Model")}
              event="model"
              value={@model}
              choices={models()}
              target={@myself}
            />
            <.choice
              id={"#{@id}-effort"}
              label={dgettext("examples", "Effort")}
              event="effort"
              value={@effort}
              choices={efforts()}
              target={@myself}
            />
          </div>
        </:tools>
      </.prompt_input>
      <p role="status" class="min-h-5 text-sm text-muted-foreground">{@sent}</p>
    </div>
    """
  end
end
