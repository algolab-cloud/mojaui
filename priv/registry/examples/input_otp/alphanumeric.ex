defmodule MojaUI.Examples.InputOtp.Alphanumeric do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputOtp
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Letters and digits")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A pattern that accepts letters and digits.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid gap-2">
      <.label for={"#{@id}-code"}>{dgettext("examples", "Backup code")}</.label>
      <.input_otp id={"#{@id}-code"} name="backup" length={6} pattern="alphanumeric" />
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Letters and digits are allowed.")}
      </p>
    </div>
    """
  end
end
