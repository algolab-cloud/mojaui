defmodule MojaUI.Examples.SignaturePad.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignaturePad

  @impl true
  def title, do: dgettext("examples", "Right to left")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The cross and the buttons change sides. The ink stays as it was drawn."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-md">
      <.signature_pad id="rtl-pad" label="التوقيع" placeholder="وقّع هنا" guide="cross" />
    </div>
    """
  end
end
