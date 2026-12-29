defmodule MojaUI.Examples.Card.Usage do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Card
  import MojaUI.Components.Progress

  def title, do: dgettext("examples", "Plan and usage")

  def description,
    do: dgettext("examples", "A figure against its limit, then what it is made of.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full justify-center p-6">
      <.card variant="frame" class="w-full max-w-md">
        <.card_header class="flex items-center justify-between">
          <.card_title>{dgettext("examples", "Three days left this month")}</.card_title>
          <.card_action>
            <.button variant="outline" size="sm">{dgettext("examples", "Change plan")}</.button>
          </.card_action>
        </.card_header>
        <.card_content class="grid gap-4">
          <div class="grid gap-2">
            <div class="flex items-baseline justify-between gap-4">
              <span class="text-sm text-muted-foreground">{dgettext("examples", "Messages sent")}</span>
              <span class="font-semibold tabular-nums">{"9,040 / 10,000"}</span>
            </div>
            <.progress value={90.4} label={dgettext("examples", "Messages sent")} />
          </div>
          <dl class="grid gap-2 border-t pt-4 text-sm">
            <div class="flex justify-between gap-4">
              <dt class="text-muted-foreground">{dgettext("examples", "Reminders")}</dt>
              <dd class="tabular-nums">{"5,210"}</dd>
            </div>
            <div class="flex justify-between gap-4">
              <dt class="text-muted-foreground">{dgettext("examples", "Receipts")}</dt>
              <dd class="tabular-nums">{"2,730"}</dd>
            </div>
            <div class="flex justify-between gap-4">
              <dt class="text-muted-foreground">{dgettext("examples", "Replies")}</dt>
              <dd class="tabular-nums">{"1,100"}</dd>
            </div>
          </dl>
        </.card_content>
      </.card>
    </div>
    """
  end
end
