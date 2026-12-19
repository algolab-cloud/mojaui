defmodule Fixture.UiTagOutsideSdkRootFail do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <ui-select id={@id}>
      {render_slot(@inner_block)}
    </ui-select>
    """
  end
end
