defmodule MojaUI.Examples.TagsInput.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.TagsInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Tags")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Type a word and press Enter to add it.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-topics"}>{dgettext("examples", "Topics")}</.label>
        <.tags_input
          id={"#{@id}-topics"}
          name="topics"
          value={[dgettext("examples", "Water"), dgettext("examples", "Roads")]}
          placeholder={dgettext("examples", "Add a topic")}
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-off"}>{dgettext("examples", "Disabled")}</.label>
        <.tags_input id={"#{@id}-off"} name="off" value={[dgettext("examples", "Schools")]} disabled />
      </div>
    </div>
    """
  end
end
