defmodule MojaUI.Examples.Checkbox.Sizes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Checkbox
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Sizes, signs and tones")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "Three sizes, a tick or a cross, and a colour that says what the choice does."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-4">
      <div class="flex items-center gap-2">
        <.checkbox id={"#{@id}-small"} name="small" size="sm" checked />
        <.label for={"#{@id}-small"} class="text-xs">{dgettext("examples", "Small")}</.label>
      </div>
      <div class="flex items-center gap-2">
        <.checkbox id={"#{@id}-done"} name="done" tone="success" checked />
        <.label for={"#{@id}-done"}>{dgettext("examples", "Order delivered")}</.label>
      </div>
      <div class="flex items-center gap-2.5">
        <.checkbox
          id={"#{@id}-delete"}
          name="delete"
          size="lg"
          tone="destructive"
          mark="x"
          checked
        />
        <.label for={"#{@id}-delete"} class="text-base">
          {dgettext("examples", "Delete the draft")}
        </.label>
      </div>
    </div>
    """
  end
end
