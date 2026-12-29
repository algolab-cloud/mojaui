defmodule MojaUI.Examples.Card.Frame do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.Card
  import MojaUI.Components.Icon
  import MojaUI.Components.IconTile

  def title, do: dgettext("examples", "Panels in a frame")

  def description,
    do: dgettext("examples", "Every card_content is a panel of its own on a muted tray.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full justify-center p-6">
      <.card variant="frame" class="w-full max-w-md">
        <.card_header class="flex items-center justify-between">
          <.card_title>{dgettext("examples", "Ways to pay")}</.card_title>
          <.card_action>
            <.button variant="outline" size="sm">
              <.icon name="plus" />{dgettext("examples", "Add")}
            </.button>
          </.card_action>
        </.card_header>
        <.card_content class="flex items-center gap-3 text-sm">
          <.icon_tile><.icon name="phone" /></.icon_tile>
          <div class="min-w-0 flex-1">
            <p class="font-medium">{dgettext("examples", "Mobile money")}</p>
            <p class="text-muted-foreground">{"•••• 4821"}</p>
          </div>
          <.badge variant="success">{dgettext("examples", "Default")}</.badge>
        </.card_content>
        <.card_content class="flex items-center gap-3 text-sm">
          <.icon_tile><.icon name="credit-card" /></.icon_tile>
          <div class="min-w-0 flex-1">
            <p class="font-medium">{dgettext("examples", "Bank card")}</p>
            <p class="text-muted-foreground">{"•••• 0934"}</p>
          </div>
          <.badge variant="warning">{dgettext("examples", "Expires soon")}</.badge>
        </.card_content>
        <.card_footer class="text-sm text-muted-foreground">
          {dgettext("examples", "Payments are taken on the first of the month.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
