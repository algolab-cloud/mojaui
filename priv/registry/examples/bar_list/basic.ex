defmodule MojaUI.Examples.BarList.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.BarList

  def title, do: dgettext("examples", "Who answered today")

  def description,
    do: dgettext("examples", "Who answered the most calls, ranked, with each share.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.bar_list
        id={"#{@id}-list"}
        title={dgettext("examples", "Who answered today")}
        note={dgettext("examples", "Calls")}
        items={[
          %{label: dgettext("examples", "AI assistant"), value: 42, tone: "primary"},
          %{label: "Neema Mushi", value: 31},
          %{label: "Juma Salim", value: 18},
          %{label: "Asha Komba", value: 9}
        ]}
      />
    </div>
    """
  end
end
