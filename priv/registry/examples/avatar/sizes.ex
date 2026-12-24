defmodule MojaUI.Examples.Avatar.Sizes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar

  def title, do: dgettext("examples", "Sizes")

  def description,
    do: dgettext("examples", "`sm`, `default` and `lg`.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-4 p-6">
      <.avatar size="sm">
        <.avatar_fallback>{"SM"}</.avatar_fallback>
      </.avatar>
      <.avatar>
        <.avatar_fallback>{"MD"}</.avatar_fallback>
      </.avatar>
      <.avatar size="lg">
        <.avatar_fallback>{"LG"}</.avatar_fallback>
      </.avatar>
    </div>
    """
  end
end
