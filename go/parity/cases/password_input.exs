defmodule Parity.Cases.PasswordInput do
  use Parity.Cases
  import MojaUI.Components.{Field, PasswordInput}

  def cases do
    looks =
      for variant <- ~w(outline filled underline),
          size <- ~w(default sm lg) do
        assigns = %{variant: variant, size: size}

        {"#{variant} #{size}",
         ~H|<.password_input id="p" name="p" value="secret" variant={@variant} size={@size} />|}
      end

    levels =
      for meter <- ~w(bars line),
          level <- 0..4 do
        assigns = %{meter: meter, level: level}

        {"#{meter} #{level}",
         ~H|<.password_input id="p" name="p" value="secret" meter={@meter} strength={@level} />|}
      end

    assigns = %{}

    looks ++
      levels ++
      [
        {"disabled", ~H|<.password_input id="p" name="p" value="secret" disabled />|},
        {"requirements", ~H|<.password_input
  id="p"
  name="p"
  value="a1"
  requirements={[%{text: "A letter", met: true}, %{text: "8 chars", met: false}]}
/>|},
        {"custom attrs", ~H|<.password_input
  id="p"
  name="p"
  value=""
  autocomplete="new-password"
  placeholder="Enter"
  class="w-64"
/>|},
        {"with an error",
         ~H"""
         <.field
           :let={c}
           id="p"
           name="p"
           label="Password"
           value="short"
           description="At least 8"
           errors={["Too short"]}
         >
           <.password_input {c} strength={1} />
         </.field>
         """}
      ]
  end
end
