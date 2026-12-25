defmodule MojaUI.Examples.TagsInput.Limit do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.TagsInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "At most three")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A highest number of tags.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-2">
      <.label for={"#{@id}-days"}>{dgettext("examples", "Market days")}</.label>
      <.tags_input
        id={"#{@id}-days"}
        name="days"
        max={3}
        placeholder={dgettext("examples", "Such as Monday")}
      />
      <p class="text-sm text-muted-foreground">{dgettext("examples", "Up to three.")}</p>
    </div>
    """
  end
end
