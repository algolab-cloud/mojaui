defmodule Parity.Cases.Avatar do
  use Parity.Cases
  import MojaUI.Components.Avatar

  def cases do
    rings =
      for ring <- ~w(none neutral primary success destructive) do
        assigns = %{ring: ring}

        {"ring #{ring}", ~H|<.avatar ring={@ring}>
  <.avatar_fallback>AJ</.avatar_fallback>
</.avatar>|}
      end

    spreads =
      for spacing <- ~w(tight default loose none) do
        assigns = %{spacing: spacing}

        {"group spread #{spacing}",
         ~H"""
         <.avatar_group spacing={@spacing} hover="spread">
           <.avatar>
             <.avatar_fallback>AJ</.avatar_fallback>
           </.avatar>
           <.avatar_group_count>+2</.avatar_group_count>
         </.avatar_group>
         """}
      end

    assigns = %{}

    rings ++
      spreads ++
      [
        {"hover grow", ~H|<.avatar hover="grow" size="lg">
  <.avatar_fallback>AJ</.avatar_fallback>
</.avatar>|},
        {"decorative image", ~H|<.avatar>
  <.avatar_image src="/img/a(1).png" alt="" /><.avatar_fallback>AJ</.avatar_fallback>
</.avatar>|},
        {"custom status label",
         ~H|<.avatar status="away" status_label="In a meeting" shape="square" pulse>
  <.avatar_fallback>BM</.avatar_fallback>
</.avatar>|}
      ]
  end
end
