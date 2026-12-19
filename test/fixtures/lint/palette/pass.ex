defmodule Fixture.PalettePass do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <div class="bg-primary text-primary-foreground hover:border-input bg-red text-redacted">
      {render_slot(@inner_block)}
    </div>
    """
  end
end
