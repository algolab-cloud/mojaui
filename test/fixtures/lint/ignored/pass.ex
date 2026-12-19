defmodule Fixture.IgnoredPass do
  @moduledoc """
  Docs may talk about `bg-red-500`, `rounded-[2px]`, `outline-none`, `~p"/x"`
  and `phx-hook="Name"` without being flagged.
  """
  use Phoenix.Component
  use Gettext, backend: MojaUI.Host.Gettext

  # A comment about bg-zinc-900 and rounded and #fff.

  @doc "Also ignored: rounded-[4px]."
  def box(assigns) do
    ~H"""
    <%!-- bg-red-500 in a comment --%>
    <div class="rounded-md">
      {dgettext("moja_ui", "A rounded corner")}
      {render_slot(@inner_block)}
    </div>
    """
  end
end
