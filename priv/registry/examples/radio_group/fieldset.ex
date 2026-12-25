defmodule MojaUI.Examples.RadioGroup.Fieldset do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RadioGroup

  def title, do: dgettext("examples", "Fieldset")

  def description,
    do: dgettext("examples", "A fieldset names the group for everyone, with a legend in view.")

  @impl true
  def render(assigns) do
    ~H"""
    <fieldset id={@id} class="grid w-full max-w-sm gap-3">
      <legend class="mb-1 text-sm font-medium">
        {dgettext("examples", "How do you want your receipt?")}
      </legend>
      <.radio_group id={"#{@id}-receipt"} name="receipt" value="sms">
        <:item value="sms" label={dgettext("examples", "Text message")} />
        <:item value="email" label={dgettext("examples", "Email")} />
        <:item value="none" label={dgettext("examples", "No receipt")} />
      </.radio_group>
    </fieldset>
    """
  end
end
