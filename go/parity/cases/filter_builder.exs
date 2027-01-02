defmodule Parity.Cases.FilterBuilder do
  use Parity.Cases
  import MojaUI.Components.FilterBuilder

  @fields [
    %{id: "name", label: "Name", type: "text", icon: "user"},
    %{
      id: "status",
      label: "Status",
      type: "select",
      options: [{"Paid", "paid"}, {"Open", "open"}, {"Late", "late"}]
    },
    %{id: "amount", label: "Amount", type: "number", unit: "TZS"},
    %{id: "due", label: "Due", type: "date"},
    %{id: "active", label: "Active", type: "boolean"}
  ]

  def cases do
    assigns = %{
      fields: @fields,
      two: %{
        "match" => "any",
        "filters" => [
          %{
            "id" => "a",
            "field" => "status",
            "operator" => "any_of",
            "value" => ["paid", "open", "late"]
          },
          %{"id" => "b", "field" => "amount", "operator" => "between", "value" => ["100", "500"]}
        ]
      },
      empty_op: %{
        "match" => "all",
        "filters" => [%{"id" => "c", "field" => "name", "operator" => "empty", "value" => nil}]
      }
    }

    [
      {"empty", ~H|<.filter_builder id="fb" fields={@fields} on_change="f" />|},
      {"two filters any",
       ~H|<.filter_builder id="fb" fields={@fields} value={@two} on_change="f" />|},
      {"empty operator",
       ~H|<.filter_builder id="fb" fields={@fields} value={@empty_op} on_change="f" />|},
      {"sm no match no clear", ~H|<.filter_builder
  id="fb"
  fields={@fields}
  value={@two}
  size="sm"
  match={false}
  clearable={false}
  add_text="Add"
  label="Narrow"
  on_change="f"
  class="gap-1"
/>|},
      {"disabled",
       ~H|<.filter_builder id="fb" fields={@fields} value={@two} disabled on_change="f" />|}
    ]
  end
end
