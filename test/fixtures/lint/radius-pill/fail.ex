defmodule Fixture.RadiusPillFail do
  use Phoenix.Component

  @base "border rounded-full px-2 text-xs"

  def box(assigns) do
    assigns = assign(assigns, :base, @base)

    ~H"""
    <div class={@base}>
      {render_slot(@inner_block)}
    </div>
    """
  end
end
