defmodule MojaUI.Examples.Drawer.Sides do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Drawer
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Sides")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The same drawer from each edge. Drag it back towards its edge to close it."
      )

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns, :sides, [
        {"top", dgettext("examples", "Top")},
        {"end", dgettext("examples", "End")},
        {"bottom", dgettext("examples", "Bottom")},
        {"start", dgettext("examples", "Start")}
      ])

    ~H"""
    <div id={@id} class="flex flex-wrap justify-center gap-2 p-6">
      <.drawer :for={{side, label} <- @sides} id={"drawer-side-#{side}"} side={side}>
        <.drawer_trigger for={"drawer-side-#{side}"} variant="outline">{label}</.drawer_trigger>
        <.drawer_content for={"drawer-side-#{side}"}>
          <.drawer_header>
            <.drawer_title for={"drawer-side-#{side}"}>
              {dgettext("examples", "Opening hours")}
            </.drawer_title>
            <.drawer_description for={"drawer-side-#{side}"}>
              {dgettext("examples", "When someone answers the phone.")}
            </.drawer_description>
          </.drawer_header>
          <dl class="grid gap-3 overflow-y-auto p-4 text-sm">
            <div :for={{days, hours} <- hours()} class="flex justify-between gap-4">
              <dt class="text-muted-foreground">{days}</dt>
              <dd class="tabular-nums">{hours}</dd>
            </div>
          </dl>
          <.drawer_footer>
            <.drawer_close for={"drawer-side-#{side}"}>
              <.button variant="outline" class="w-full">{dgettext("examples", "Close")}</.button>
            </.drawer_close>
          </.drawer_footer>
        </.drawer_content>
      </.drawer>
    </div>
    """
  end

  defp hours do
    [
      {dgettext("examples", "Monday to Friday"), "08:00–18:00"},
      {dgettext("examples", "Saturday"), "09:00–14:00"},
      {dgettext("examples", "Sunday"), dgettext("examples", "Closed")}
    ]
  end
end
