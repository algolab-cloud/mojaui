defmodule MojaUI.Examples.Card.Feature do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Icon
  import MojaUI.Components.IconTile

  def title, do: dgettext("examples", "Tile, text and a link")

  def description,
    do: dgettext("examples", "A row of cards that each lead somewhere.")

  defp features do
    [
      {"send", dgettext("examples", "Reminders"),
       dgettext("examples", "A message goes out before an invoice is due.")},
      {"chart-column", dgettext("examples", "Reports"),
       dgettext("examples", "See what came in, by week and by month.")},
      {"users", dgettext("examples", "Team"),
       dgettext("examples", "Each person sees only what they need.")}
    ]
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-3xl gap-4 p-6 sm:grid-cols-3">
      <.card :for={{icon, title, text} <- features()} variant="outline" size="sm">
        <.card_content class="flex h-full flex-col items-start gap-3 text-sm">
          <.icon_tile variant="soft"><.icon name={icon} /></.icon_tile>
          <p class="font-medium">{title}</p>
          <p class="text-muted-foreground">{text}</p>
          <a
            href="#"
            aria-label={dgettext("examples", "Read more: %{title}", title: title)}
            class="mt-auto inline-flex items-center gap-1 font-medium text-primary underline-offset-4 hover:underline"
          >
            {dgettext("examples", "Read more")}
            <.icon name="chevron-right" class="size-3.5 rtl:-scale-x-100" />
          </a>
        </.card_content>
      </.card>
    </div>
    """
  end
end
