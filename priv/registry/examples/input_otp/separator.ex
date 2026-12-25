defmodule MojaUI.Examples.InputOtp.Separator do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputOtp
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "With a separator")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Split a long code into groups that are easier to read.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid gap-2">
      <.label for={"#{@id}-code"}>{dgettext("examples", "Verification code")}</.label>
      <.input_otp id={"#{@id}-code"} name="code" length={6} groups={[3, 3]} />
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Six digits, in two groups of three.")}
      </p>
    </div>
    """
  end
end
