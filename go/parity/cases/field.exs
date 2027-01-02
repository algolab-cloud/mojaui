defmodule Parity.Cases.Field do
  use Parity.Cases
  import MojaUI.Components.Field
  import MojaUI.Components.Input
  import MojaUI.Components.Select

  def cases do
    sides =
      for orientation <- ~w(vertical horizontal) do
        assigns = %{orientation: orientation}

        {orientation,
         ~H"""
         <.field
           :let={c}
           id="email"
           name="email"
           value="a"
           label="Email"
           description="We never share it."
           errors={["Too short", "No @", "Too short"]}
           mark="required"
           orientation={@orientation}
         >
           <.input {c} type="email" />
         </.field>
         """}
      end

    assigns = %{}

    sides ++
      [
        {"plain", ~H|<.field :let={c} id="n" name="n" label="Name"><.input {c} /></.field>|},
        {"one error animated",
         ~H"""
         <.field :let={c} id="n" name="n" label="Name" errors={["Too short"]} animate disabled>
           <.input {c} />
         </.field>
         """},
        {"above optional",
         ~H"""
         <.field
           :let={c}
           id="n"
           name="n"
           label="Name"
           description="Help"
           description_position="above"
           mark="optional"
         >
           <.input {c} />
         </.field>
         """},
        {"with select",
         ~H"""
         <.field :let={c} id="m" name="m" value="b" label="Method" errors={["No"]}>
           <.select {c} options={[{"A", "a"}, {"B", "b"}]} />
         </.field>
         """}
      ]
  end
end
