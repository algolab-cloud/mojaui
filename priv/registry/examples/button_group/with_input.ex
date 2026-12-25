defmodule MojaUI.Examples.ButtonGroup.WithInput do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "With an input and text")

  def description,
    do: dgettext("examples", "An input joined to its button.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-6 p-6">
      <.button_group id="group-search" label={dgettext("examples", "Search")} class="w-full max-w-sm">
        <.input
          placeholder={dgettext("examples", "Search…")}
          aria-label={dgettext("examples", "Search")}
        />
        <.button variant="outline" size="icon" label={dgettext("examples", "Search")}>
          <.icon name="search" />
        </.button>
      </.button_group>
      <.button_group
        id="group-address"
        label={dgettext("examples", "Web address")}
        class="w-full max-w-sm"
      >
        <.button_group_text>{"https://"}</.button_group_text>
        <.input placeholder="mysite" aria-label={dgettext("examples", "Site name")} />
        <.button_group_text>{".com"}</.button_group_text>
      </.button_group>
    </div>
    """
  end
end
