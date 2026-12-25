defmodule MojaUI.Examples.Popover.LiveContent do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Popover
  import MojaUI.Components.Input
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Content the server updates")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The content keeps updating while it is open.")

  # Each tick the server changes the text and the list inside the open
  # popover, while the person types a note in it.
  @impl MojaUIDocs.Example
  def tick?, do: true

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.popover id="popover-live">
        <.popover_trigger for="popover-live">{dgettext("examples", "Queue")}</.popover_trigger>
        <.popover_content for="popover-live">
          <div class="grid gap-4">
            <.popover_header>
              <.popover_title for="popover-live">
                {dgettext("examples", "Calls waiting")}
              </.popover_title>
              <.popover_description for="popover-live">
                {dgettext("examples", "%{count} people are waiting.", count: waiting(@tick))}
              </.popover_description>
            </.popover_header>
            <ul id="popover-live-rows" class="grid gap-1 text-sm">
              <li :for={n <- rows(@tick)} id={"popover-live-row-#{n}"} class="flex justify-between">
                <span>{dgettext("examples", "Caller %{n}", n: n)}</span>
                <span class="text-muted-foreground">
                  {dgettext("examples", "%{s} s", s: @tick - n + 1)}
                </span>
              </li>
            </ul>
            <div class="grid gap-2">
              <.label for="popover-live-note">{dgettext("examples", "Note")}</.label>
              <.input id="popover-live-note" name="note" autocomplete="off" />
            </div>
          </div>
        </.popover_content>
      </.popover>
    </div>
    """
  end

  defp waiting(tick), do: rem(tick, 5) + 1

  defp rows(tick), do: Enum.to_list(tick..max(tick - 2, 0)//-1)
end
