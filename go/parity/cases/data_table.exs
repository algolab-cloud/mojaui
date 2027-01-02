defmodule Parity.Cases.DataTable do
  use Parity.Cases
  import MojaUI.Components.{Button, DataTable}
  alias MojaUI.TableQuery

  @rows [
    %{id: 1, name: "Amina", city: "Arusha", amount: 1200, active: true},
    %{id: 2, name: "Baraka", city: "Moshi", amount: 850, active: false},
    %{id: 3, name: "Neema", city: "Tanga", amount: 2400, active: true}
  ]

  def cases do
    q_sel = TableQuery.new(page_size: 2, selected: ["1"])
    q_all = TableQuery.new(selected: ["1", "2", "3"])

    q_edit =
      TableQuery.new()
      |> TableQuery.edit(%{"id" => "1", "column" => "name", "value" => "Amina K."}, fn _, _, v ->
        {:ok, v}
      end)
      |> TableQuery.edit(%{"id" => "2", "column" => "amount", "value" => "-5"}, fn _, _, _ ->
        {:error, "Must be positive"}
      end)

    q_filter =
      TableQuery.new(filter_keys: ~w(name city))
      |> TableQuery.filter(%{
        "filter" => %{"name" => %{"has" => "a"}, "city" => %{"is" => "Arusha"}}
      })

    q_view =
      TableQuery.new(columns: "city,-amount,name", size: "sm", striped: true, lines: "cells")

    q_group_closed = TableQuery.new(groups: "closed")
    q_pin = TableQuery.new(pins: %{"1" => "top", "3" => "bottom"})

    tree = [
      %{
        id: "p1",
        name: "Parent",
        kids: [%{id: "c1", name: "Child", kids: []}]
      }
    ]

    q_tree = TableQuery.new(branches: ["p1"])

    assigns = %{
      rows: @rows,
      q_sel: q_sel,
      q_all: q_all,
      q_edit: q_edit,
      q_filter: q_filter,
      q_view: q_view,
      q_group_closed: q_group_closed,
      q_pin: q_pin,
      tree: tree,
      q_tree: q_tree
    }

    [
      {"plain",
       ~H"""
       <.data_table id="dt" label="People" rows={@rows}>
         <:col :let={r} label="Name" mobile="title">{r.name}</:col>
         <:col :let={r} label="City" mobile="hidden">{r.city}</:col>
         <:col :let={r} label="Amount" align="end">{r.amount}</:col>
       </.data_table>
       """},
      {"empty default",
       ~H"""
       <.data_table id="dt" label="People" rows={[]}>
         <:col :let={r} label="Name">{r.name}</:col>
       </.data_table>
       """},
      {"loading",
       ~H"""
       <.data_table id="dt" label="People" rows={[]} query={@q_sel} loading>
         <:col :let={r} label="Name">{r.name}</:col>
       </.data_table>
       """},
      {"error custom with retry",
       ~H"""
       <.data_table id="dt" label="People" rows={[]} error="Server unreachable" on_retry="retry">
         <:col :let={r} label="Name">{r.name}</:col>
       </.data_table>
       """},
      {"selected partial and bulk",
       ~H"""
       <.data_table id="dt" label="People" rows={@rows} query={@q_sel} on_select="select" on_page="page">
         <:col :let={r} label="Name">{r.name}</:col>
         <:col :let={r} label="City">{r.city}</:col>
         <:bulk :let={keys}>
           <.button size="sm" variant="outline">Archive {length(keys)}</.button>
         </:bulk>
       </.data_table>
       """},
      {"selected all and csv export",
       ~H"""
       <.data_table
         id="dt"
         label="People"
         rows={@rows}
         query={@q_all}
         on_select="select"
         on_export="export"
         export_formats={["csv"]}
       >
         <:col :let={r} label="Name">{r.name}</:col>
       </.data_table>
       """},
      {"editable draft and refused",
       ~H"""
       <.data_table
         id="dt"
         label="People"
         rows={@rows}
         query={@q_edit}
         on_edit="edit"
         on_save="save"
         on_discard="discard"
       >
         <:col :let={r} label="Name" key="name" editable="text">{r.name}</:col>
         <:col :let={r} label="Amount" key="amount" editable="number" align="end">{r.amount}</:col>
         <:col label="Active" key="active" editable="switch"></:col>
       </.data_table>
       """},
      {"filters slot and inline filters",
       ~H"""
       <.data_table id="dt" label="People" rows={@rows} query={@q_filter} on_filter="filter">
         <:filters>
           <p class="text-xs text-muted-foreground">Active filters</p>
         </:filters>
         <:col :let={r} label="Name" key="name" filter="text">{r.name}</:col>
         <:col :let={r} label="City" key="city" filter={[{"Arusha", "Arusha"}, {"Moshi", "Moshi"}]}>
           {r.city}
         </:col>
       </.data_table>
       """},
      {"view overrides and resizable",
       ~H"""
       <.data_table id="dt" label="People" rows={@rows} query={@q_view} on_view="view" resizable>
         <:col :let={r} label="Name" key="name" always width={180}>{r.name}</:col>
         <:col :let={r} label="City" key="city">{r.city}</:col>
         <:col :let={r} label="Amount" key="amount" align="end">{r.amount}</:col>
       </.data_table>
       """},
      {"groups closed with total and group_count",
       ~H"""
       <.data_table
         id="dt"
         label="People"
         rows={@rows}
         total={10}
         query={@q_group_closed}
         group_by={:city}
         group_count={fn _ -> 3 end}
         on_group="group"
       >
         <:col :let={r} label="Name">{r.name}</:col>
         <:col :let={r} label="Amount" align="end" subtotal={fn _rows, key -> key <> ": 100" end}>
           {r.amount}
         </:col>
       </.data_table>
       """},
      {"pinned top and bottom",
       ~H"""
       <.data_table id="dt" label="People" rows={@rows} query={@q_pin} scroll_class="max-h-60">
         <:col :let={r} label="Name">{r.name}</:col>
         <:col :let={r} label="City">{r.city}</:col>
       </.data_table>
       """},
      {"tree without guides",
       ~H"""
       <.data_table
         id="dt"
         label="Tasks"
         rows={@tree}
         query={@q_tree}
         children={:kids}
         on_branch="branch"
         guides={false}
       >
         <:col :let={r} label="Name">{r.name}</:col>
       </.data_table>
       """},
      {"more loading",
       ~H"""
       <.data_table id="dt" label="People" rows={@rows} more="loading" on_more="more">
         <:col :let={r} label="Name">{r.name}</:col>
       </.data_table>
       """},
      {"more end",
       ~H"""
       <.data_table id="dt" label="People" rows={@rows} more="end" on_more="more">
         <:col :let={r} label="Name">{r.name}</:col>
       </.data_table>
       """},
      {"more error",
       ~H"""
       <.data_table id="dt" label="People" rows={@rows} more="error" on_more="more">
         <:col :let={r} label="Name">{r.name}</:col>
       </.data_table>
       """},
      {"non-word row key and row_attrs",
       ~H"""
       <.data_table
         id="dt"
         label="People"
         rows={[%{id: "a/b c", name: "Amina"}]}
         row_attrs={fn _ -> %{class: "bg-accent/20", "data-mark": "yes"} end}
       >
         <:col :let={r} label="Name">{r.name}</:col>
       </.data_table>
       """}
    ]
  end
end
