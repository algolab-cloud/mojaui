defmodule Parity.Cases.Resizable do
  use Parity.Cases
  import MojaUI.Components.Resizable

  def cases do
    assigns = %{}

    [
      {"default",
       ~H"""
       <.resizable_panel_group id="r">
         <.resizable_panel id="r-a">A</.resizable_panel>
         <.resizable_handle />
         <.resizable_panel id="r-b">B</.resizable_panel>
       </.resizable_panel_group>
       """},
      {"step and custom handle",
       ~H"""
       <.resizable_panel_group id="r" orientation="vertical" step={5} class="h-40">
         <.resizable_panel id="r-a" default_size={40} min_size={20} max_size={80} class="p-2">
           A
         </.resizable_panel>
         <.resizable_handle with_handle label="Drag divider" class="bg-primary" />
         <.resizable_panel id="r-b" default_size={60}>B</.resizable_panel>
       </.resizable_panel_group>
       """}
    ]
  end
end
