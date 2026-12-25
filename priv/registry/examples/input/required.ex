defmodule MojaUI.Examples.Input.Required do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Required")

  def description,
    do:
      dgettext(
        "examples",
        "The required attribute is passed to the input. Say it in words too, not with a mark alone."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.field :let={c} id={"#{@id}-phone"} label={dgettext("examples", "Phone number (required)")}>
        <.input {c} name="phone" type="tel" autocomplete="tel" required />
      </.field>
    </div>
    """
  end
end
