defmodule Fixture.VerifiedRoutePass do
  use Phoenix.Component

  attr :navigate, :string, required: true

  def box(assigns) do
    ~H"""
    <.link navigate={@navigate}>
      {render_slot(@inner_block)}
    </.link>
    """
  end
end
