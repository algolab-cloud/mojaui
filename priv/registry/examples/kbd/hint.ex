defmodule MojaUI.Examples.Kbd.Hint do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Kbd

  def title, do: dgettext("examples", "In a hint")

  def description,
    do: dgettext("examples", "A shortcut beside the thing it does.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-6 p-6">
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Press")}
        <.kbd_group>
          <.kbd>{"Ctrl"}</.kbd><.kbd>{"K"}</.kbd>
        </.kbd_group>
        {dgettext("examples", "to open the search.")}
      </p>
      <%!-- A static copy of a tooltip's surface: a kbd takes the colours of
           `[data-slot=tooltip-content]`. The real tooltip is the tooltip component. --%>
      <div
        data-slot="tooltip-content"
        class="inline-flex items-center gap-2 rounded-md bg-foreground px-3 py-1.5 text-xs text-background"
      >
        {dgettext("examples", "Save")}
        <.kbd_group>
          <.kbd>{"Ctrl"}</.kbd><.kbd>{"S"}</.kbd>
        </.kbd_group>
      </div>
    </div>
    """
  end
end
