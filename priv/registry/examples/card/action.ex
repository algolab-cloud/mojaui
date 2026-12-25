defmodule MojaUI.Examples.Card.Action do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Card

  def title, do: dgettext("examples", "With an action")

  def description,
    do: dgettext("examples", "card_action sits at the end of the header.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full justify-center p-6">
      <.card class="w-full max-w-sm">
        <.card_header class="border-b">
          <.card_title>{dgettext("examples", "Team members")}</.card_title>
          <.card_description>
            {dgettext("examples", "Three people can edit this account.")}
          </.card_description>
          <.card_action>
            <.button variant="link">{dgettext("examples", "Invite")}</.button>
          </.card_action>
        </.card_header>
        <.card_content class="grid gap-2 text-sm">
          <p>{"Amina Juma"}</p>
          <p>{"Baraka Mushi"}</p>
          <p>{"Neema Kileo"}</p>
        </.card_content>
        <.card_footer class="border-t">
          <p class="text-sm text-muted-foreground">
            {dgettext("examples", "Updated today")}
          </p>
        </.card_footer>
      </.card>
    </div>
    """
  end
end
