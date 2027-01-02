defmodule Parity.Cases.CellChart do
  use Parity.Cases
  import MojaUI.Components.CellChart

  def cases do
    assigns = %{}

    [
      {"line hidden value and custom width",
       ~H"""
       <.cell_line points={[10, 20, 15]} label="Trend" show_value={false} width={96} tone="success" />
       """},
      {"bar missing value",
       ~H"""
       <.cell_bar value={nil} max={100} />
       """},
      {"bar over max",
       ~H"""
       <.cell_bar value={125} max={100} tone="destructive" />
       """},
      {"ring zero and full",
       ~H"""
       <div>
         <.cell_ring value={0} max={50} tone="muted" />
         <.cell_ring value={50} max={50} display="Full" tone="success" />
       </div>
       """},
      {"change down good and nil",
       ~H"""
       <div>
         <.cell_change value={-4.2} good="down" unit=" pts" />
         <.cell_change value={6} good="down" />
         <.cell_change value={nil} />
       </div>
       """},
      {"score nil and custom max",
       ~H"""
       <div>
         <.cell_score value={nil} />
         <.cell_score value={3} max={4} tone="chart-2" />
       </div>
       """},
      {"heat min and nil",
       ~H"""
       <div>
         <.cell_heat value={15} min={10} max={20} tone="success" />
         <.cell_heat value={nil} max={20} tone="destructive" />
       </div>
       """}
    ]
  end
end
