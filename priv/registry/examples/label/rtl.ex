defmodule MojaUI.Examples.Label.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Input
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The label aligns with the start of its control.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="grid w-full max-w-sm gap-2">
      <.label for={"#{@id}-name"}>{"الاسم الكامل"}</.label>
      <.input id={"#{@id}-name"} name="name_ar" />
    </div>
    """
  end
end
