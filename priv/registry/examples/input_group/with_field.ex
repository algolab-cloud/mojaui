defmodule MojaUI.Examples.InputGroup.WithField do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "In a field")

  def description,
    do:
      dgettext(
        "examples",
        "Inside a field the group gets the label, the help text and the error."
      )

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :errors, [dgettext("examples", "That address is taken.")])

    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-8">
      <.field :let={c} id={"#{@id}-name"} label={dgettext("examples", "Name")}>
        <.input {c} name="name" />
      </.field>

      <.field
        :let={c}
        id={"#{@id}-site"}
        label={dgettext("examples", "Website")}
        description={dgettext("examples", "Without the https://")}
      >
        <.input_group>
          <.input_group_addon>
            <.input_group_text>{"https://"}</.input_group_text>
          </.input_group_addon>
          <.input_group_input {c} name="site" />
        </.input_group>
      </.field>

      <.field :let={c} id={"#{@id}-handle"} label={dgettext("examples", "Handle")} errors={@errors}>
        <.input_group>
          <.input_group_addon>
            <.input_group_text>@</.input_group_text>
          </.input_group_addon>
          <.input_group_input {c} name="handle" value="amina" />
        </.input_group>
      </.field>
    </div>
    """
  end
end
