defmodule MojaUI.Examples.RadioGroup.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RadioGroup

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The circles move to the right and arrow keys follow.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-sm">
      <.radio_group id={"#{@id}-pay"} name="pay_ar" value="cash" aria-label="طريقة الدفع">
        <:item value="cash" label="نقدا عند الاستلام" />
        <:item value="card" label="بطاقة" />
      </.radio_group>
    </div>
    """
  end
end
