defmodule MojaUI.Examples.BarList.Hover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.BarList

  def title, do: dgettext("examples", "Movement under the pointer")

  def description,
    do:
      dgettext(
        "examples",
        "The other bars step back while you read one."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.bar_list
        id={"#{@id}-list"}
        hover="dim"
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
