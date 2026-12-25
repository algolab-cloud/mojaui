defmodule MojaUI.Examples.Tooltip.Sides do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tooltip
  import MojaUI.Components.Button

  @impl true
  def title, do: dgettext("examples", "Sides")

  @impl true
  def description,
    do: dgettext("examples", "On any of the four sides.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-4 p-20">
      <.tooltip :for={{side, label} <- sides()} id={"sides-#{side}"}>
        <.tooltip_trigger>
          <.button variant="outline">
            {label}
          </.button>
        </.tooltip_trigger>
        <.tooltip_content side={side}>
          <p>{dgettext("examples", "Add to library")}</p>
        </.tooltip_content>
      </.tooltip>
    </div>
    """
  end

  defp sides do
    [
      {"left", dgettext("examples", "Left")},
      {"top", dgettext("examples", "Top")},
      {"bottom", dgettext("examples", "Bottom")},
      {"right", dgettext("examples", "Right")}
    ]
  end
end
