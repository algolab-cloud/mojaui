defmodule MojaUI.Examples.Select.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Select

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The list opens aligned to the right.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar">
      <.select
        id={"#{@id}-city"}
        name="city_ar"
        label="المدينة"
        placeholder="اختر المدينة"
        options={[{"دار السلام", "dar"}, {"أروشا", "arusha"}, {"دودوما", "dodoma"}]}
        class="w-48"
      />
    </div>
    """
  end
end
