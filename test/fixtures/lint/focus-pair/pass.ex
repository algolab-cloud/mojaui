defmodule Fixture.FocusPairPass do
  use Phoenix.Component

  def field(assigns) do
    ~H"""
    <input class="outline-none focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring" />
    <button class="outline-none">
      {render_slot(@inner_block)}
    </button>
    <button class="focus-visible:ring-1">
      {render_slot(@inner_block)}
    </button>
    """
  end
end
