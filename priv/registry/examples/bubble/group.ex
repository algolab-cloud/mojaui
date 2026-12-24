defmodule MojaUI.Examples.Bubble.Group do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble

  def title, do: dgettext("examples", "Group")

  def description,
    do: dgettext("examples", "Several messages from one person sit close together.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-4 p-6">
      <.bubble_group>
        <.bubble variant="muted">
          <.bubble_content>{dgettext("examples", "I checked the meter.")}</.bubble_content>
        </.bubble>
        <.bubble variant="muted">
          <.bubble_content>{dgettext("examples", "It reads 4,821.")}</.bubble_content>
        </.bubble>
        <.bubble variant="muted">
          <.bubble_content>{dgettext("examples", "I will send a photo.")}</.bubble_content>
        </.bubble>
      </.bubble_group>
      <.bubble_group>
        <.bubble align="end">
          <.bubble_content>{dgettext("examples", "Thank you.")}</.bubble_content>
        </.bubble>
        <.bubble align="end">
          <.bubble_content>{dgettext("examples", "No rush.")}</.bubble_content>
        </.bubble>
      </.bubble_group>
    </div>
    """
  end
end
