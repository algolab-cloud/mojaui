defmodule Fixture.RadiusPillPass do
  use Phoenix.Component

  @base "border rounded-sm px-2 text-xs"
  @dot "size-2 rounded-full px-0 bg-primary"

  def box(assigns) do
    assigns = assign(assigns, base: @base, dot: @dot)

    ~H"""
    <div class={@base}>
      <i class={@dot}></i>
      {render_slot(@inner_block)}
    </div>
    """
  end
end
