defmodule MojaUI.Examples.Input.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Text starts at the right and the label follows it.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-sm">
      <.field
        :let={c}
        id={"#{@id}-name"}
        label="اسم المتجر"
        description="يظهر على كل إيصال."
      >
        <.input {c} name="shop_ar" placeholder="متجر الزاوية" />
      </.field>
    </div>
    """
  end
end
