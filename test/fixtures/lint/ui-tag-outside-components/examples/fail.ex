defmodule Fixture.UiTagOutsideComponentsExampleFail do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <MojaUI.SDK.sdk_root id={@id} strategy={:ignore}>
      <ui-select>
        {render_slot(@inner_block)}
      </ui-select>
    </MojaUI.SDK.sdk_root>
    """
  end
end
