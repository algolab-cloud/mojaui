defmodule MojaUI.Examples.InputOtp.Invalid do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputOtp

  def title, do: dgettext("examples", "Invalid")

  def description,
    do:
      dgettext(
        "examples",
        "A wrong code gets the danger border and a message that says what to do."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-center gap-2">
      <.input_otp
        id={"#{@id}-code"}
        name="code"
        value="000000"
        length={6}
        groups={[3, 3]}
        invalid
        label={dgettext("examples", "Verification code")}
        aria-describedby={"#{@id}-error"}
      />
      <p id={"#{@id}-error"} class="text-sm text-destructive">
        {dgettext("examples", "That code is not right. Ask for a new one.")}
      </p>
    </div>
    """
  end
end
