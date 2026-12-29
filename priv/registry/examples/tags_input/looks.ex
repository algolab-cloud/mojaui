defmodule MojaUI.Examples.TagsInput.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.TagsInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Looks")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The looks of an input, and tags that move into place.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-filled"}>{dgettext("examples", "Filled")}</.label>
        <.tags_input
          id={"#{@id}-filled"}
          name="filled"
          variant="filled"
          animate
          value={[
            dgettext("examples", "Water"),
            dgettext("examples", "Roads"),
            dgettext("examples", "Schools")
          ]}
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-underline"}>{dgettext("examples", "Underline")}</.label>
        <.tags_input
          id={"#{@id}-underline"}
          name="underline"
          variant="underline"
          animate
          value={[dgettext("examples", "Water")]}
        />
      </div>
    </div>
    """
  end
end
