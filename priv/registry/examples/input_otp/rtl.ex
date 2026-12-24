defmodule MojaUI.Examples.InputOtp.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputOtp

  def title, do: dgettext("examples", "Right to left")

  def description,
    do:
      dgettext(
        "examples",
        "Codes are read left to right even on a right-to-left page, so keep the field itself in that direction."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="flex flex-col items-center gap-2">
      <p class="text-sm">{"رمز التحقق"}</p>
      <div dir="ltr">
        <.input_otp
          id={"#{@id}-code"}
          name="code_ar"
          length={6}
          groups={[3, 3]}
          label="رمز التحقق"
        />
      </div>
    </div>
    """
  end
end
