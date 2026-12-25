defmodule MojaUI.Examples.Input.FieldGroup do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Field group")

  def description,
    do: dgettext("examples", "Several fields stacked with even spacing make a small form.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <.field :let={c} id={"#{@id}-name"} label={dgettext("examples", "Name")}>
        <.input {c} name="name" autocomplete="name" />
      </.field>
      <.field
        :let={c}
        id={"#{@id}-email"}
        label={dgettext("examples", "Email")}
        description={dgettext("examples", "We send the receipt here.")}
      >
        <.input {c} name="email" type="email" autocomplete="email" />
      </.field>
      <div class="flex gap-2">
        <.button type="button">{dgettext("examples", "Save")}</.button>
        <.button type="button" variant="outline">{dgettext("examples", "Cancel")}</.button>
      </div>
    </div>
    """
  end
end
