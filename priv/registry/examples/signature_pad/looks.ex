defmodule MojaUI.Examples.SignaturePad.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignaturePad

  @impl true
  def title, do: dgettext("examples", "Pens and looks")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The pen, the ink, the guide line, the box and the place of the buttons are attributes."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-3xl gap-6 sm:grid-cols-2">
      <.signature_pad
        id="look-fine"
        label={dgettext("examples", "Fine pen")}
        placeholder={dgettext("examples", "Fine pen")}
        pen="fine"
        tone="info"
        controls="inside"
        typed={false}
      />
      <.signature_pad
        id="look-broad"
        label={dgettext("examples", "Broad pen")}
        placeholder={dgettext("examples", "Broad pen")}
        pen="broad"
        variant="filled"
        controls="inside"
        guide="cross"
        typed={false}
      />
      <.signature_pad
        id="look-dashed"
        label={dgettext("examples", "Dashed box, no line")}
        placeholder={dgettext("examples", "Dashed box, no line")}
        variant="dashed"
        guide="none"
      />
      <.signature_pad
        id="look-disabled"
        label={dgettext("examples", "Disabled")}
        size="sm"
        disabled
      />
    </div>
    """
  end
end
