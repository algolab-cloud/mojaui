defmodule Fixture.RingOpacityPass do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <div class="focus-visible:ring-ring ring-ring-offset">
      {render_slot(@inner_block)}
    </div>
    """
  end
end
