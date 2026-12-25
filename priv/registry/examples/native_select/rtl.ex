defmodule MojaUI.Examples.NativeSelect.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.NativeSelect

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The arrow moves to the left edge.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-xs">
      <.native_select
        id={"#{@id}-city"}
        name="city_ar"
        aria-label="المدينة"
        options={[{"دار السلام", "dar"}, {"أروشا", "arusha"}]}
      />
    </div>
    """
  end
end
