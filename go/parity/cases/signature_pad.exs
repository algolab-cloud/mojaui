defmodule Parity.Cases.SignaturePad do
  use Parity.Cases
  import MojaUI.Components.SignaturePad

  @path "M10,10L20,20Z"
  @png "data:image/png;base64,iVBORw0KGgo="

  def cases do
    assigns = %{path: @path, png: @png}

    [
      {"default", ~H|<.signature_pad id="sig" />|},
      {"typed mode", ~H|<.signature_pad id="sig" name="doc[sig]" typed_value="Amina" />|},
      {"path and primary",
       ~H|<.signature_pad id="sig" value={@path} tone="primary" size="lg" controls="inside" />|},
      {"png and full",
       ~H|<.signature_pad id="sig" value={@png} format="png" size="full" readonly />|},
      {"signature path", ~H|<.signature id="s" value={@path} tone="info" animate />|},
      {"signature png", ~H|<.signature value={@png} label="Receipt" />|},
      {"signature typed", ~H|<.signature id="s" typed="Amina" tone="primary" class="w-60" />|},
      {"signature empty", ~H|<.signature />|}
    ]
  end
end
