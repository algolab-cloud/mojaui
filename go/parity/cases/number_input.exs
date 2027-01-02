defmodule Parity.Cases.NumberInput do
  use Parity.Cases
  import MojaUI.Components.{Field, NumberInput}

  def cases do
    looks =
      for variant <- ~w(outline filled underline),
          size <- ~w(default sm lg),
          controls <- ~w(split end none) do
        assigns = %{variant: variant, size: size, controls: controls}

        {"#{variant} #{size} #{controls}",
         ~H|<.number_input id="n" name="n" value="2" variant={@variant} size={@size} controls={@controls} />|}
      end

    assigns = %{}

    looks ++
      [
        {"at the lowest",
         ~H|<.number_input id="n" name="n" value="1" min={1} max={3} step={0.5} animate />|},
        {"at the highest", ~H|<.number_input id="n" name="n" value="3.0" min={1} max={3} />|},
        {"no number", ~H|<.number_input id="n" name="n" value="-" min={1} max={3} />|},
        {"empty", ~H|<.number_input id="n" name="n" value={nil} placeholder="0" class="w-32" />|},
        {"disabled",
         ~H|<.number_input id="n" name="n" value="2" disabled decrease_label="Fewer" increase_label="More" />|},
        {"with an error",
         ~H"""
         <.field :let={c} id="n" name="n" label="N" value="2" errors={["No"]}>
           <.number_input {c} />
         </.field>
         """}
      ]
  end
end
