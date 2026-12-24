defmodule MojaUI.Examples.BarList.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.BarList

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Bars grow from the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-xl p-6">
      <.bar_list
        id="bar-list-rtl"
        title={dgettext("examples", "Top pages")}
        items={[
          %{label: dgettext("examples", "Prices"), value: 120},
          %{label: dgettext("examples", "Contact"), value: 74},
          %{label: dgettext("examples", "Help"), value: 33}
        ]}
      />
    </div>
    """
  end
end
