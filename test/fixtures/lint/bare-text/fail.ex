defmodule Fixture.BareTextFail do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <div>
      <span>Close</span>
      {render_slot(@inner_block)}
    </div>
    """
  end
end
