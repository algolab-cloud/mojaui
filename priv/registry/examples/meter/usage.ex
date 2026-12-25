defmodule MojaUI.Examples.Meter.Usage do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Meter

  def title, do: dgettext("examples", "Usage in a card")

  def description,
    do: dgettext("examples", "Several limits of a plan, each with its own words.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.card>
        <.card_header>
          <.card_title>{dgettext("examples", "This month")}</.card_title>
          <.card_description>
            {dgettext("examples", "Your plan resets on the first.")}
          </.card_description>
        </.card_header>
        <.card_content class="grid gap-5">
          <div
            :for={
              {key, name, value, max, text} <- [
                {"calls", dgettext("examples", "Call minutes"), 420, 600, "420 / 600"},
                {"sms", "SMS", 180, 1000, "180 / 1000"},
                {"seats", dgettext("examples", "Seats"), 5, 5, "5 / 5"}
              ]
            }
            class="grid gap-1.5"
          >
            <div class="flex justify-between text-sm">
              <span>{name}</span><span class="tabular-nums text-muted-foreground">{text}</span>
            </div>
            <.meter
              id={"#{@id}-#{key}"}
              value={value}
              max={max}
              label={name}
              valuetext={text}
              tone={if value >= max, do: "primary", else: "neutral"}
            />
          </div>
        </.card_content>
      </.card>
    </div>
    """
  end
end
