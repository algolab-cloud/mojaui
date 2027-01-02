defmodule Parity.Cases.IconTile do
  use Parity.Cases
  import MojaUI.Components.{Icon, IconTile}

  def cases do
    looks =
      for variant <- ~w(outline raised soft solid frame),
          size <- ~w(xs sm default lg xl) do
        assigns = %{variant: variant, size: size}

        {"#{variant} #{size}",
         ~H|<.icon_tile variant={@variant} size={@size}><.icon name="bell" /></.icon_tile>|}
      end

    assigns = %{}

    looks ++
      [
        {"solid primary",
         ~H|<.icon_tile variant="solid" tone="primary" class="shadow-md">A</.icon_tile>|},
        {"outline warning hover grow",
         ~H|<.icon_tile variant="outline" tone="warning" hover="grow"><.icon name="info" /></.icon_tile>|}
      ]
  end
end
