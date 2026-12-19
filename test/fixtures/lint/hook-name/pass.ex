defmodule Fixture.HookNamePass do
  use Phoenix.Component

  def box(assigns) do
    ~H"""
    <div id={@id} phx-hook=".Tabs">
      {render_slot(@inner_block)}
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Tabs">
      export default { mounted() {} }
    </script>
    """
  end
end
