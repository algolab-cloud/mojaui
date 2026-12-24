defmodule MojaUI.Examples.FilterChip.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.FilterChip

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Chips run from the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="flex flex-wrap items-center gap-2 p-6">
      <.filter_chip
        id="chip-rtl-status"
        label={dgettext("examples", "Status")}
        value={dgettext("examples", "Paid")}
        active
      />
      <.filter_chip id="chip-rtl-branch" label={dgettext("examples", "Branch")} />
    </div>
    """
  end
end
