defmodule MojaUI.Examples.Avatar.Status do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar

  def title, do: dgettext("examples", "Status")

  def description,
    do:
      dgettext(
        "examples",
        "A dot with a word for a screen reader. The light says that it is live."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center gap-6 p-2">
      <.avatar size="lg" status="online" pulse>
        <.avatar_fallback>{"AJ"}</.avatar_fallback>
      </.avatar>
      <.avatar size="lg" status="away">
        <.avatar_fallback>{"BM"}</.avatar_fallback>
      </.avatar>
      <.avatar status="busy">
        <.avatar_fallback>{"NK"}</.avatar_fallback>
      </.avatar>
      <.avatar size="sm" status="offline">
        <.avatar_fallback>{"P"}</.avatar_fallback>
      </.avatar>
    </div>
    """
  end
end
