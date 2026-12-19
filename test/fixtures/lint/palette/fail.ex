defmodule Fixture.PaletteFail do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <div class="bg-red-500 text-zinc-900 hover:border-blue-200/50">
      {render_slot(@inner_block)}
    </div>
    """
  end
end
