defmodule Parity.Cases.Tabs do
  use Parity.Cases
  import MojaUI.Components.Tabs

  def cases do
    assigns = %{}

    [
      {"default horizontal",
       ~H"""
       <.tabs id="t1" value="a" class="w-full">
         <.tabs_list for="t1" label="Sections">
           <.tabs_trigger for="t1" value="a">One</.tabs_trigger>
           <.tabs_trigger for="t1" value="b" disabled>Two</.tabs_trigger>
         </.tabs_list>
         <.tabs_content for="t1" value="a" selected>Panel A</.tabs_content>
         <.tabs_content for="t1" value="b">Panel B</.tabs_content>
       </.tabs>
       """},
      {"vertical line manual",
       ~H"""
       <.tabs id="t2" orientation="vertical" activation="manual">
         <.tabs_list for="t2" variant="line">
           <.tabs_trigger for="t2" value="a.1">A.1</.tabs_trigger>
           <.tabs_trigger for="t2" value="b/2">B/2</.tabs_trigger>
         </.tabs_list>
         <.tabs_content for="t2" value="a.1">First</.tabs_content>
         <.tabs_content for="t2" value="b/2">Second</.tabs_content>
       </.tabs>
       """},
      {"nav line with href",
       ~H"""
       <.nav_tabs id="nt" label="Settings" value="b" variant="line" class="w-full">
         <:item value="a" href="/a">A</:item>
         <:item value="b" href="/b" class="font-bold">B</:item>
       </.nav_tabs>
       """}
    ]
  end
end
