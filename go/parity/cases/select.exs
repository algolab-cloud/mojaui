defmodule Parity.Cases.Select do
  use Parity.Cases
  import MojaUI.Components.Select

  def cases do
    assigns = %{}

    [
      {"empty", food(%{value: nil})},
      {"value", food(%{value: "b"})},
      {"all option",
       ~H|<.select id="s" name="s" value="" options={[{"All", ""}, {"Paid", "paid"}]} />|},
      {"look",
       ~H"""
       <.select
         id="s"
         name="s"
         placeholder="Pick"
         size="sm"
         side="top"
         align="end"
         disabled
         required
         class="w-[180px]"
         content_class="max-h-40"
       />
       """},
      {"parts",
       ~H"""
       <.select id="s" name="s" label="Food" on_change="chosen">
         <.select_group>
           <.select_label>Fruits</.select_label>
           <.select_item value="apple" label="Apple">Apple</.select_item>
         </.select_group>
         <.select_separator />
         <.select_item value="carrot" disabled>Carrot</.select_item>
       </.select>
       """}
    ]
  end

  defp food(assigns) do
    ~H"""
    <.select
      id="s"
      name="s"
      value={@value}
      label="Food"
      options={[{"A", "a"}, {"Group", [{"B", "b"}, [key: "C", value: "c", disabled: true]]}]}
    />
    """
  end
end
