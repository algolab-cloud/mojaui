defmodule MojaUI.Examples.PhoneInput.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.PhoneInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Looks")

  @impl MojaUIDocs.Example
  def description, do: dgettext("examples", "The looks of an input.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-outline"}>{dgettext("examples", "Outline")}</.label>
        <.phone_input
          id={"#{@id}-outline"}
          name="outline"
          variant="outline"
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-filled"}>{dgettext("examples", "Filled")}</.label>
        <.phone_input
          id={"#{@id}-filled"}
          name="filled"
          variant="filled"
        />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-underline"}>{dgettext("examples", "Underline")}</.label>
        <.phone_input
          id={"#{@id}-underline"}
          name="underline"
          variant="underline"
        />
      </div>
    </div>
    """
  end
end
