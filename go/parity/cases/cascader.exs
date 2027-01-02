defmodule Parity.Cases.Cascader do
  use Parity.Cases
  import MojaUI.Components.Cascader

  @tree [
    {"Dar", "dar", [{"Ilala", "ilala", [{"Upanga", "upanga"}]}]},
    {"Zanzibar", "znz"}
  ]

  def cases do
    assigns = %{tree: @tree}

    [
      {"empty", ~H|<.cascader id="c" name="place" label="Place" options={@tree} />|},
      {"path value", ~H|<.cascader
  id="c"
  name="place"
  value="upanga"
  label="Place"
  options={@tree}
  levels={["Region", "District", "Ward"]}
/>|},
      {"last and columns",
       ~H|<.cascader id="c" value="upanga" view="columns" show="last" label="Place" options={@tree} />|},
      {"any level clearable sm", ~H|<.cascader
  id="c"
  value="dar"
  any_level
  clearable
  searchable={false}
  size="sm"
  placeholder="Pick"
  label="Place"
  options={@tree}
  on_change="picked"
/>|},
      {"disabled lg",
       ~H|<.cascader id="c" value="znz" size="lg" disabled label="Place" options={@tree} class="w-60" />|},
      {"invalid and describedby",
       ~H|<.cascader id="c" name="place" options={@tree} aria-describedby="c-desc" aria-invalid="true" />|}
    ]
  end
end
