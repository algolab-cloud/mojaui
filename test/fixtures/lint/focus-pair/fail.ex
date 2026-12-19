defmodule Fixture.FocusPairFail do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <button class="outline-none focus-visible:ring-[3px] focus-visible:border-ring">
      {render_slot(@inner_block)}
    </button>
    """
  end
end
