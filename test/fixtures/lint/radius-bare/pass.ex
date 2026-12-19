defmodule Fixture.RadiusBarePass do
  use Phoenix.Component

  @base "border rounded-md px-2 rounded-full"

  def box(assigns) do
    assigns = assign(assigns, :base, @base)

    ~H"""
    <div class={@base}>
      {render_slot(@inner_block)}
    </div>
    """
  end
end
