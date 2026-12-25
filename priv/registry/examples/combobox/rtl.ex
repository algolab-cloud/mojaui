defmodule MojaUI.Examples.Combobox.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Combobox

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The list and the chevron follow the direction.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-xs p-6">
      <.combobox
        id="combobox-rtl"
        name="fruit"
        label={dgettext("examples", "Fruit")}
        placeholder={dgettext("examples", "Select a fruit")}
        class="w-full"
        options={[
          {dgettext("examples", "Mango"), "mango"},
          {dgettext("examples", "Banana"), "banana"},
          {dgettext("examples", "Orange"), "orange"}
        ]}
      />
    </div>
    """
  end
end
