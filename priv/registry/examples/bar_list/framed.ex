defmodule MojaUI.Examples.BarList.Framed do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.BarList

  def title, do: dgettext("examples", "Framed, with text values")

  def description,
    do: dgettext("examples", "A bordered list whose values are written as money.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.bar_list
        id={"#{@id}-list"}
        framed
        title={dgettext("examples", "Revenue by line")}
        items={[
          %{label: dgettext("examples", "Support"), value: 1_200_000, display: "TZS 1.2M"},
          %{label: dgettext("examples", "Sales"), value: 800_000, display: "TZS 0.8M"},
          %{label: dgettext("examples", "Billing"), value: 300_000, display: "TZS 0.3M"}
        ]}
      />
    </div>
    """
  end
end
