defmodule Parity.Cases.Checkbox do
  use Parity.Cases
  import MojaUI.Components.{Checkbox, Field}

  def cases do
    looks =
      for size <- ~w(default sm lg),
          tone <- ~w(primary success destructive),
          mark <- ~w(check x) do
        assigns = %{size: size, tone: tone, mark: mark}

        {"#{size} #{tone} #{mark}",
         ~H|<.checkbox id="c" name="c" size={@size} tone={@tone} mark={@mark} checked />|}
      end

    assigns = %{}

    looks ++
      [
        {"value true checks box", ~H|<.checkbox id="c" name="c" value="true" />|},
        {"group box no hidden", ~H|<.checkbox id="c" name="roles[]" value="admin" checked />|},
        {"hidden_input false", ~H|<.checkbox id="c" name="c" hidden_input={false} />|},
        {"indeterminate with field description",
         ~H"""
         <.field :let={c} id="c" name="c" label="All" description="Pick some">
           <.checkbox {c} indeterminate />
         </.field>
         """},
        {"disabled with hidden", ~H|<.checkbox id="c" name="c" disabled />|}
      ]
  end
end
