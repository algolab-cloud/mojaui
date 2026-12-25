defmodule MojaUI.Examples.Field.Description do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Description and orientation")

  def description,
    do: dgettext("examples", "Help text under a control, and a label beside one.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-8">
      <.field
        :let={c}
        id={"#{@id}-username"}
        label={dgettext("examples", "Username")}
        description={dgettext("examples", "This is your public name. You can change it later.")}
      >
        <.input {c} placeholder={dgettext("examples", "amina")} />
      </.field>

      <.field
        :let={c}
        id={"#{@id}-city"}
        orientation="horizontal"
        label={dgettext("examples", "City")}
        description={dgettext("examples", "Where you live.")}
      >
        <.input {c} class="w-40" placeholder={dgettext("examples", "Dodoma")} />
      </.field>

      <.field
        :let={c}
        id={"#{@id}-locked"}
        disabled
        label={dgettext("examples", "Account number")}
        description={dgettext("examples", "A disabled field dims its label.")}
      >
        <.input {c} value="0042-1187" />
      </.field>
    </div>
    """
  end
end
