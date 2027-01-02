defmodule Parity.Cases.HoldButton do
  use Parity.Cases
  import MojaUI.Components.HoldButton

  def cases do
    assigns = %{}

    [
      {"default", ~H|<.hold_button id="h" on_confirm="delete">Hold to delete</.hold_button>|},
      {"primary tone",
       ~H|<.hold_button id="h" on_confirm="send" tone="primary" variant="secondary" size="sm" duration={800}>Hold to send</.hold_button>|},
      {"custom again and disabled",
       ~H|<.hold_button id="h" on_confirm="go" again_text="Once more" disabled class="w-40">Hold</.hold_button>|}
    ]
  end
end
