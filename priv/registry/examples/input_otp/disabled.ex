defmodule MojaUI.Examples.InputOtp.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputOtp

  def title, do: dgettext("examples", "Disabled")

  def description,
    do: dgettext("examples", "A disabled code field shows its value and takes no input.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center">
      <.input_otp
        id={"#{@id}-code"}
        name="code"
        value="4821"
        length={6}
        disabled
        label={dgettext("examples", "Code already used")}
      />
    </div>
    """
  end
end
