defmodule Fixture.BareTextPass do
  use Phoenix.Component
  use Gettext, backend: MojaUI.Host.Gettext

  def box(assigns) do
    ~H"""
    <div class="[&>svg]:size-4" aria-hidden="true">
      <span>{dgettext("moja_ui", "Close")}</span>
      <code>mix moja_ui.add button</code>
      <!-- a note for the reader -->
      <span>{@count} / {@total}</span>
      &nbsp; {render_slot(@inner_block)}
    </div>
    """
  end
end
