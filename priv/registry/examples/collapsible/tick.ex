defmodule MojaUI.Examples.Collapsible.Tick do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Collapsible
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Open across server updates")

  def description,
    do: dgettext("examples", "Stays open while the server updates the page.")

  # The docs route ticks this example once a second, so the browser tests can
  # check that an open section stays open while the server patches it.
  def tick?, do: true

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6" data-tick={@tick}>
      <.collapsible id="collapsible-tick" class="flex w-full max-w-sm flex-col gap-2">
        <.collapsible_trigger
          id="collapsible-tick-trigger"
          label={dgettext("examples", "Toggle details")}
          class={button_variants(variant: "outline", size: "icon") <> " self-start"}
        >
          <.icon name="chevrons-up-down" />
        </.collapsible_trigger>
        <.collapsible_content class="rounded-md border px-4 py-3 text-sm">
          <p id="collapsible-tick-count">
            {dgettext("examples", "Server updates: %{count}", count: @tick)}
          </p>
        </.collapsible_content>
      </.collapsible>
    </div>
    """
  end
end
