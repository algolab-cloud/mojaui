defmodule MojaUI.Examples.Checkbox.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Checkbox
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "Checkbox")

  def description,
    do: dgettext("examples", "A box with a label.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="flex items-center gap-3">
        <.checkbox id={"#{@id}-terms"} name="terms" />
        <.label for={"#{@id}-terms"}>{dgettext("examples", "Accept terms and conditions")}</.label>
      </div>
      <div class="flex items-center gap-3">
        <.checkbox id={"#{@id}-news"} name="news" checked />
        <.label for={"#{@id}-news"}>{dgettext("examples", "Send me the newsletter")}</.label>
      </div>
    </div>
    """
  end
end
