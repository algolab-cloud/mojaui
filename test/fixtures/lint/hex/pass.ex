defmodule Fixture.HexPass do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <div id={"item-#{@id}"} class="bg-primary" data-ref="a&#35;b">
      {render_slot(@inner_block)}
    </div>
    """
  end
end
