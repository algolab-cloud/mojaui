defmodule Parity.Cases.InputOtp do
  use Parity.Cases
  import MojaUI.Components.{Field, InputOtp}

  def cases do
    looks =
      for variant <- ~w(joined separate),
          size <- ~w(default sm lg) do
        assigns = %{variant: variant, size: size}

        {"#{variant} #{size}",
         ~H|<.input_otp id="o" name="o" value="12" length={4} variant={@variant} size={@size} />|}
      end

    assigns = %{}

    looks ++
      [
        {"groups and alphanumeric",
         ~H|<.input_otp id="o" name="o" value="A1B2C3D" length={6} groups={[2, 2, 2]} pattern="alphanumeric" />|},
        {"masked", ~H|<.input_otp id="o" name="o" value="123" length={4} mask />|},
        {"success true animate",
         ~H|<.input_otp id="o" name="o" value="1234" length={4} success={true} animate />|},
        {"success false",
         ~H|<.input_otp id="o" name="o" value="12" length={4} success={false} />|},
        {"success ignored when invalid",
         ~H|<.input_otp id="o" name="o" value="1234" length={4} success={true} invalid />|},
        {"on_complete and disabled",
         ~H|<.input_otp id="o" name="o" length={4} disabled label="Code" on_complete="done" class="mt-2" />|},
        {"with an error",
         ~H"""
         <.field :let={c} id="o" name="o" label="Code" value="12" errors={["Short"]}>
           <.input_otp {c} length={4} />
         </.field>
         """}
      ]
  end
end
