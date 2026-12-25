defmodule MojaUI.Examples.Input.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Input
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "Input")

  def description,
    do: dgettext("examples", "The default and small heights.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-email"}>{dgettext("examples", "Email")}</.label>
        <.input
          id={"#{@id}-email"}
          type="email"
          autocomplete="email"
          placeholder={dgettext("examples", "name@example.com")}
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-small"}>{dgettext("examples", "Small")}</.label>
        <.input
          id={"#{@id}-small"}
          size="sm"
          placeholder={dgettext("examples", "A shorter input, h-8")}
        />
      </div>
    </div>
    """
  end
end
