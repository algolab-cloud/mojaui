defmodule Parity.Cases.Panel do
  use Parity.Cases
  import MojaUI.Components.Panel

  def cases do
    headings =
      for h <- ~w(h2 h3 h4 h5 h6) do
        assigns = %{h: h}

        {"heading #{h}",
         ~H"""
         <.panel heading={@h}>
           <:header title="Summary" /> Body
         </.panel>
         """}
      end

    assigns = %{}

    headings ++
      [
        {"flush", ~H|<.panel flush><:header title="Table" />Rows</.panel>|},
        {"band no note", ~H|<.band title="Section" class="my-2" />|},
        {"facts columns",
         ~H"""
         <.facts layout="columns">
           <:row label="A">1</:row>
           <:row label="B">2</:row>
         </.facts>
         """}
      ]
  end
end
