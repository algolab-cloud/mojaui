defmodule MojaUI.Examples.Avatar.Hover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar

  def title, do: dgettext("examples", "Movement under the pointer")

  def description,
    do:
      dgettext(
        "examples",
        "The group opens, so each person is seen whole. The last picture grows."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-6 p-6">
      <.avatar_group hover="spread" class="me-8">
        <.avatar :for={initials <- ["AJ", "BM", "CK", "DS"]}>
          <.avatar_fallback>{initials}</.avatar_fallback>
        </.avatar>
        <.avatar_group_count>+3</.avatar_group_count>
      </.avatar_group>
      <.avatar size="lg" hover="grow">
        <.avatar_fallback>{"AJ"}</.avatar_fallback>
      </.avatar>
    </div>
    """
  end
end
