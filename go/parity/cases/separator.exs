defmodule Parity.Cases.Separator do
  use Parity.Cases
  import MojaUI.Components.Separator

  def cases do
    lines =
      for orientation <- ~w(horizontal vertical),
          variant <- ~w(solid dashed dotted fade) do
        assigns = %{orientation: orientation, variant: variant}

        {"#{orientation} #{variant}",
         ~H|<.separator orientation={@orientation} variant={@variant} />|}
      end

    labelled =
      for align <- ~w(start center end),
          variant <- ~w(solid dashed dotted fade) do
        assigns = %{align: align, variant: variant}

        {"label #{align} #{variant}",
         ~H|<.separator align={@align} variant={@variant}>or</.separator>|}
      end

    assigns = %{}

    lines ++
      labelled ++
      [
        {"semantic horizontal", ~H|<.separator decorative={false} class="my-2" data-x="1" />|},
        {"semantic vertical", ~H|<.separator decorative={false} orientation="vertical" />|}
      ]
  end
end
