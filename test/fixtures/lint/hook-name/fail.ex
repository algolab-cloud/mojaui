defmodule Fixture.HookNameFail do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <div id={@id} phx-hook="Tabs">
      {render_slot(@inner_block)}
    </div>
    """
  end
end
