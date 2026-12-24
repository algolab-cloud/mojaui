defmodule MojaUI.Examples.InputOtp.Pattern do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputOtp

  def title, do: dgettext("examples", "Pattern")

  def description,
    do:
      dgettext(
        "examples",
        "The pattern decides which characters can be typed: digits only, or letters and digits."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-center gap-6">
      <div class="grid justify-items-center gap-2">
        <p class="text-sm font-medium">{dgettext("examples", "Digits only")}</p>
        <.input_otp
          id={"#{@id}-digits"}
          name="digits"
          length={4}
          pattern="digits"
          label={dgettext("examples", "Digits only")}
        />
      </div>
      <div class="grid justify-items-center gap-2">
        <p class="text-sm font-medium">{dgettext("examples", "Letters and digits")}</p>
        <.input_otp
          id={"#{@id}-mixed"}
          name="mixed"
          length={4}
          pattern="alphanumeric"
          label={dgettext("examples", "Letters and digits")}
        />
      </div>
    </div>
    """
  end
end
