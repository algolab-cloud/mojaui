defmodule MojaUI.Examples.Popover.Placement do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Popover

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Sides and alignment")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Every side and alignment.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid gap-6 py-32">
      <div class="flex flex-wrap items-center justify-center gap-4">
        <.popover :for={{side, label} <- sides()} id={"popover-side-#{side}"}>
          <.popover_trigger for={"popover-side-#{side}"}>{label}</.popover_trigger>
          <.popover_content for={"popover-side-#{side}"} side={side} class="w-48 text-sm">
            <.popover_title for={"popover-side-#{side}"}>{label}</.popover_title>
            <.popover_description for={"popover-side-#{side}"}>
              {dgettext("examples", "It opens on this side of the button.")}
            </.popover_description>
          </.popover_content>
        </.popover>
      </div>
      <div class="flex flex-wrap items-center justify-center gap-4">
        <.popover :for={{align, label} <- aligns()} id={"popover-align-#{align}"}>
          <.popover_trigger for={"popover-align-#{align}"} class="w-40">{label}</.popover_trigger>
          <.popover_content for={"popover-align-#{align}"} align={align} class="text-sm">
            <.popover_title for={"popover-align-#{align}"}>{label}</.popover_title>
            <.popover_description for={"popover-align-#{align}"}>
              {dgettext("examples", "It lines up with this edge of the button.")}
            </.popover_description>
          </.popover_content>
        </.popover>
      </div>
    </div>
    """
  end

  defp sides do
    [
      {"top", dgettext("examples", "Top")},
      {"right", dgettext("examples", "Right")},
      {"bottom", dgettext("examples", "Bottom")},
      {"left", dgettext("examples", "Left")}
    ]
  end

  defp aligns do
    [
      {"start", dgettext("examples", "Start")},
      {"center", dgettext("examples", "Centre")},
      {"end", dgettext("examples", "End")}
    ]
  end
end
