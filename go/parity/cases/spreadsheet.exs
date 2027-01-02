defmodule Parity.Cases.Spreadsheet do
  use Parity.Cases
  import MojaUI.Components.Spreadsheet

  alias MojaUI.TableQuery

  def cases do
    rows = [
      %{id: "1", item: "Tea", qty: 5, active: true},
      %{id: "2", item: "Sugar", qty: 10, active: false}
    ]

    with_drafts =
      TableQuery.new()
      |> TableQuery.edit(%{"id" => "1", "column" => "qty", "value" => "8"}, fn _, _, t ->
        {:ok, String.to_integer(t)}
      end)

    with_refused =
      with_drafts
      |> TableQuery.edit(%{"id" => "2", "column" => "qty", "value" => "-1"}, fn _, _, _ ->
        {:error, "Must be positive"}
      end)

    assigns = %{
      rows: rows,
      empty_q: TableQuery.new(),
      drafts_q: with_drafts,
      refused_q: with_refused
    }

    [
      {"minimal without undo",
       ~H"""
       <.spreadsheet id="sp-min" label="Grid" rows={@rows} query={@empty_q} on_edit="edit">
         <:col label="Item" key="item" kind="text" />
         <:col label="Qty" key="qty" kind="number" />
         <:col label="On" key="active" kind="switch" />
       </.spreadsheet>
       """},
      {"with drafts and save buttons",
       ~H"""
       <.spreadsheet
         id="sp-drafts"
         label="Grid"
         rows={@rows}
         query={@drafts_q}
         on_edit="edit"
         on_undo="undo"
         on_save="save"
         on_discard="discard"
         scroll_class="max-h-60"
         class="mt-2"
       >
         <:col label="Item" key="item" kind="text" />
         <:col label="Qty" key="qty" kind="number" />
       </.spreadsheet>
       """},
      {"with refused cell",
       ~H"""
       <.spreadsheet
         id="sp-ref"
         label="Grid"
         rows={@rows}
         query={@refused_q}
         on_edit="edit"
         on_save="save"
         on_discard="discard"
       >
         <:col label="Item" key="item" kind="text" />
         <:col label="Qty" key="qty" kind="number" />
       </.spreadsheet>
       """},
      {"empty rows",
       ~H"""
       <.spreadsheet id="sp-empty" label="Empty" rows={[]} query={@empty_q} on_edit="edit">
         <:col label="Item" key="item" />
       </.spreadsheet>
       """}
    ]
  end
end
