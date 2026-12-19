defmodule Fixture.RingOpacityFail do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <div class="focus-visible:ring-ring/50">
      {render_slot(@inner_block)}
    </div>
    """
  end
end
