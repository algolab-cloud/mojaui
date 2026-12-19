defmodule Fixture.RadiusArbitraryPass do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <div class="rounded-md rounded-t-lg rounded-xs">
      {render_slot(@inner_block)}
    </div>
    """
  end
end
