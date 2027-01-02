defmodule Parity.Cases.ToggleGroup do
  use Parity.Cases
  import MojaUI.Components.ToggleGroup

  def cases do
    looks =
      for type <- ~w(single multiple),
          variant <- ~w(default outline),
          size <- ~w(default sm lg) do
        assigns = %{type: type, variant: variant, size: size}
        value = if type == "multiple", do: ["a", "b"], else: "a"
        assigns = Map.put(assigns, :value, value)

        {"#{type} #{variant} #{size}",
         ~H"""
         <.toggle_group id="tg" type={@type} variant={@variant} size={@size} value={@value} label="Pick">
           <:item value="a">Alpha</:item>
           <:item value="b" class="px-4">Beta</:item>
         </.toggle_group>
         """}
      end

    assigns = %{}

    looks ++
      [
        {"empty single",
         ~H"""
         <.toggle_group id="tg" label="Empty">
           <:item value="a">Alpha</:item>
         </.toggle_group>
         """},
        {"empty multiple",
         ~H"""
         <.toggle_group id="tg" type="multiple" value={[]} label="Empty">
           <:item value="a">Alpha</:item>
         </.toggle_group>
         """}
      ]
  end
end
