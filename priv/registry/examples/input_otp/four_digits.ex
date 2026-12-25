defmodule MojaUI.Examples.InputOtp.FourDigits do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputOtp

  def title, do: dgettext("examples", "Four digits")

  def description,
    do: dgettext("examples", "A short code such as a PIN.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center">
      <.input_otp
        id={"#{@id}-pin"}
        name="pin"
        length={4}
        label={dgettext("examples", "Four digit PIN")}
      />
    </div>
    """
  end
end
