defmodule Parity.Cases.RadioGroup do
  use Parity.Cases
  import MojaUI.Components.{Label, RadioGroup}

  def cases do
    looks =
      for variant <- ~w(default card),
          orientation <- ~w(vertical horizontal),
          size <- ~w(default sm lg) do
        assigns = %{variant: variant, orientation: orientation, size: size}

        {"#{variant} #{orientation} #{size}",
         ~H"""
         <.radio_group
           id="rg"
           name="rg"
           value="a"
           variant={@variant}
           orientation={@orientation}
           size={@size}
           aria-label="Pick"
         >
           <:item value="a" label="Alpha" description="First" />
           <:item value="b" label="Beta" disabled />
         </.radio_group>
         """}
      end

    assigns = %{}

    looks ++
      [
        {"custom inner block",
         ~H"""
         <.radio_group :let={g} id="rg" name="rg" value="x" aria-label="Custom">
           <div class="flex items-center gap-3">
             <.radio_group_item {g} value="x" id="rg-x" />
             <.label for="rg-x">X</.label>
           </div>
         </.radio_group>
         """},
        {"custom item id and class",
         ~H"""
         <.radio_group id="rg" value="a" aria-label="Custom">
           <:item value="a" id="custom-a" label="A" class="mt-2" />
         </.radio_group>
         """}
      ]
  end
end
