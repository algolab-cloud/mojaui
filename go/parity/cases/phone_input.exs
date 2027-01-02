defmodule Parity.Cases.PhoneInput do
  use Parity.Cases
  import MojaUI.Components.PhoneInput

  def cases do
    assigns = %{}

    [
      {"empty", ~H|<.phone_input id="p" name="phone" />|},
      {"value tz", ~H|<.phone_input id="p" name="phone" value="+255712345678" />|},
      {"value us", ~H|<.phone_input id="p" name="phone" value="+12025550199" />|},
      {"countries",
       ~H|<.phone_input id="p" name="phone" default_country="KE" countries={~w(KE TZ UG)} />|},
      {"filled sm",
       ~H|<.phone_input id="p" name="phone" variant="filled" size="sm" placeholder="712 345 678" />|},
      {"underline lg disabled",
       ~H|<.phone_input id="p" name="phone" variant="underline" size="lg" disabled required class="w-60" />|},
      {"invalid",
       ~H|<.phone_input id="p" name="phone" aria-invalid="true" aria-describedby="p-err" />|}
    ]
  end
end
