defmodule Parity.Cases.NativeSelect do
  use Parity.Cases
  import MojaUI.Components.{Field, NativeSelect}

  def cases do
    looks =
      for variant <- ~w(outline filled underline),
          size <- ~w(default sm lg) do
        assigns = %{variant: variant, size: size}

        {"#{variant} #{size}", ~H|<.native_select
  id="s"
  name="s"
  variant={@variant}
  size={@size}
  options={[{"One", "1"}, {"Two", "2"}]}
/>|}
      end

    assigns = %{}

    looks ++
      [
        {"multiple", ~H|<.native_select
  id="s"
  name="s[]"
  multiple
  value={["a", "c"]}
  options={[{"A", "a"}, {"B", "b"}, {"C", "c"}]}
/>|},
        {"wrapper and class", ~H|<.native_select
  id="s"
  wrapper_class="w-48"
  class="font-medium"
  prompt="Pick"
  options={[{"One", "1"}]}
/>|},
        {"disabled with field error",
         ~H"""
         <.field :let={c} id="s" name="s" label="Choice" errors={["Required"]}>
           <.native_select {c} disabled options={[{"One", "1"}]} />
         </.field>
         """},
        {"parts with selected",
         ~H"""
         <.native_select id="s" name="s">
           <.native_select_optgroup label="Group">
             <.native_select_option value="a" selected>Alpha</.native_select_option>
             <.native_select_option value="b" disabled>Beta</.native_select_option>
           </.native_select_optgroup>
         </.native_select>
         """}
      ]
  end
end
