defmodule Fixture.HexFail do
  use Phoenix.Component

  @styles "bg-[#1a2b3c] text-sm"

  def box(assigns) do
    assigns = assign(assigns, :styles, @styles)

    ~H"""
    <div class={@styles} style="color: #fff">
      {render_slot(@inner_block)}
    </div>
    """
  end
end
