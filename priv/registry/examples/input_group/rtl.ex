defmodule MojaUI.Examples.InputGroup.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Start and end addons swap sides with the reading direction.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-sm">
      <.input_group>
        <.input_group_addon><.icon name="search" /></.input_group_addon>
        <.input_group_input
          name="q_ar"
          aria-label="بحث"
          placeholder="ابحث في الطلبات"
        />
        <.input_group_addon align="inline-end">
          <.input_group_button variant="secondary">{"بحث"}</.input_group_button>
        </.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
