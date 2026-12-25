defmodule MojaUI.Examples.ToggleGroup.Custom do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ToggleGroup

  def title, do: dgettext("examples", "Custom items")

  def description,
    do: dgettext("examples", "Each item can hold more than one line.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center">
      <.toggle_group
        id={"#{@id}-weight"}
        type="single"
        variant="outline"
        value="light"
        label={dgettext("examples", "Text weight")}
        class="[&_button]:h-auto [&_button]:flex-col [&_button]:gap-1 [&_button]:px-5 [&_button]:py-3"
      >
        <:item value="light">
          <span class="text-2xl font-light">{"Aa"}</span><span class="text-xs">{dgettext(
            "examples",
            "Light"
          )}</span>
        </:item>
        <:item value="medium">
          <span class="text-2xl font-medium">{"Aa"}</span><span class="text-xs">{dgettext(
            "examples",
            "Medium"
          )}</span>
        </:item>
        <:item value="bold">
          <span class="text-2xl font-bold">{"Aa"}</span><span class="text-xs">{dgettext(
            "examples",
            "Bold"
          )}</span>
        </:item>
      </.toggle_group>
    </div>
    """
  end
end
