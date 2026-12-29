defmodule MojaUI.Examples.RadioGroup.Cards do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RadioGroup

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Cards")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "Each item is a card that can be pressed anywhere, with an icon and a line of help."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.radio_group
        id={"#{@id}-send"}
        name="send"
        value="phone"
        variant="card"
        orientation="horizontal"
        aria-label={dgettext("examples", "Send the receipt by")}
      >
        <:item
          value="phone"
          icon="phone"
          label={dgettext("examples", "Phone")}
          description={dgettext("examples", "Arrives at once.")}
        />
        <:item
          value="email"
          icon="mail"
          label={dgettext("examples", "Email")}
          description={dgettext("examples", "With the receipt attached.")}
        />
      </.radio_group>
    </div>
    """
  end
end
