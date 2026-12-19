defmodule Fixture.RadiusArbitraryFail do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <div class="rounded-[2px] rounded-t-[6px]">
      {render_slot(@inner_block)}
    </div>
    """
  end
end
