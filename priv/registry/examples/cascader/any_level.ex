defmodule MojaUI.Examples.Cascader.AnyLevel do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Cascader

  @impl true
  def title, do: dgettext("examples", "Any level, and sizes")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "A whole category can be chosen too. An option can be disabled, and the choice taken back."
      )

  defp goods do
    [
      %{
        label: dgettext("examples", "For building"),
        value: "building",
        children: [
          {dgettext("examples", "Cement"), "cement"},
          %{label: dgettext("examples", "Roof sheets"), value: "sheets", disabled: true},
          {dgettext("examples", "Paint"), "paint"}
        ]
      },
      {dgettext("examples", "Water"), "water",
       [{dgettext("examples", "Pipes"), "pipes"}, {dgettext("examples", "Tanks"), "tanks"}]},
      {dgettext("examples", "Other"), "other"}
    ]
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, goods: goods())

    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-4">
      <.cascader
        id="goods"
        value="cement"
        options={@goods}
        any_level
        clearable
        label={dgettext("examples", "Kind of goods")}
      />
      <.cascader
        id="goods-small"
        value="pipes"
        options={@goods}
        size="sm"
        searchable={false}
        label={dgettext("examples", "Small, with no search")}
      />
      <.cascader
        id="goods-off"
        value="paint"
        options={@goods}
        size="lg"
        disabled
        label={dgettext("examples", "Disabled")}
      />
    </div>
    """
  end
end
