defmodule Parity.Cases.Spinner do
  use Parity.Cases
  import MojaUI.Components.Spinner

  def cases do
    assigns = %{}

    [
      {"default", ~H|<.spinner />|},
      {"sm", ~H|<.spinner size="sm" />|},
      {"lg", ~H|<.spinner size="lg" />|},
      {"xl", ~H|<.spinner size="xl" />|},
      {"label and class", ~H|<.spinner label="Saving" class="text-muted-foreground" />|},
      {"dots", ~H|<.spinner variant="dots" size="lg" />|},
      {"bars", ~H|<.spinner variant="bars" size="sm" />|},
      {"grid", ~H|<.spinner variant="grid" size="xl" label="Checking" />|}
    ]
  end
end
