defmodule MojaUI.Examples.Collapsible.Tick do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Collapsible
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.Components.Icon

  @impl true
  def title, do: dgettext("examples", "Open across server updates")

  # The docs route ticks this example once a second, so the browser tests can
  # check that an open section stays open while the server patches it.
  @impl true
  def tick?, do: true

  @impl true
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
