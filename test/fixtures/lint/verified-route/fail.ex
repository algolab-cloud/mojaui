defmodule Fixture.VerifiedRouteFail do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <.link navigate={~p"/settings"}>
      {render_slot(@inner_block)}
    </.link>
    """
  end
end
