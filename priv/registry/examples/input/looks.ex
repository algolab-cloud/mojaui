defmodule MojaUI.Examples.Input.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Input
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Looks")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A border, a grey ground or one line below, and two other heights.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-outline"}>{dgettext("examples", "Outline")}</.label>
        <.input
          id={"#{@id}-outline"}
          variant="outline"
          placeholder={dgettext("examples", "Your name")}
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-filled"}>{dgettext("examples", "Filled")}</.label>
        <.input
          id={"#{@id}-filled"}
          variant="filled"
          placeholder={dgettext("examples", "Your name")}
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-underline"}>{dgettext("examples", "Underline")}</.label>
        <.input
          id={"#{@id}-underline"}
          variant="underline"
          placeholder={dgettext("examples", "Your name")}
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-small"}>{dgettext("examples", "Small")}</.label>
        <.input id={"#{@id}-small"} size="sm" placeholder={dgettext("examples", "Your name")} />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-large"}>{dgettext("examples", "Large")}</.label>
        <.input id={"#{@id}-large"} size="lg" placeholder={dgettext("examples", "Your name")} />
      </div>
    </div>
    """
  end
end
