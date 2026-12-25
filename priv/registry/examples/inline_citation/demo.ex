defmodule MojaUI.Examples.InlineCitation.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.HoverCard

  def title, do: dgettext("examples", "Sources in the text")

  def description,
    do:
      dgettext(
        "examples",
        "Rest on a number for a look at the source. Pressing it goes to the list, so touch and screen readers miss nothing."
      )

  defp sources do
    [
      %{
        n: 1,
        site: "drying.example",
        title: dgettext("examples", "Drying coffee on raised beds"),
        text: dgettext("examples", "Turn the beans every hour in the first three days.")
      },
      %{
        n: 2,
        site: "harvest.example",
        title: dgettext("examples", "Moisture before storage"),
        text: dgettext("examples", "Beans keep best at 11 to 12% moisture.")
      }
    ]
  end

  attr :id, :string, required: true
  attr :source, :map, required: true

  defp cite(assigns) do
    ~H"""
    <.hover_card id={"#{@id}-cite-#{@source.n}"} delay={200}>
      <.hover_card_trigger>
        <.badge
          variant="secondary"
          href={"##{@id}-source-#{@source.n}"}
          aria-label={
            dgettext("examples", "Source %{n}: %{title}", n: @source.n, title: @source.title)
          }
          class="px-1.5"
        >
          {@source.n}
        </.badge>
      </.hover_card_trigger>
      <.hover_card_content class="grid gap-1 text-sm">
        <span class="text-xs text-muted-foreground">{@source.site}</span>
        <span class="font-medium">{@source.title}</span>
        <span class="text-muted-foreground">{@source.text}</span>
      </.hover_card_content>
    </.hover_card>
    """
  end

  @impl true
  def render(assigns) do
    [first, second] = sources()
    assigns = assign(assigns, first: first, second: second, sources: sources())

    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-6 text-sm leading-relaxed">
      <div class="grid gap-3">
        <div>
          {dgettext(
            "examples",
            "Spread the beans in a thin layer and turn them often in the first days, when they are wettest."
          )}
          <.cite id={@id} source={@first} />
        </div>
        <div>
          {dgettext(
            "examples",
            "Do not store them by the calendar but by what the meter says: dry enough not to mould, not so dry that they crack."
          )}
          <.cite id={@id} source={@second} />
        </div>
      </div>
      <ol class="grid gap-2 border-t pt-4 text-muted-foreground">
        <li
          :for={source <- @sources}
          id={"#{@id}-source-#{source.n}"}
          class="flex gap-2 rounded-md target:bg-muted"
        >
          <span class="tabular-nums">{source.n}.</span>
          <span class="min-w-0">
            <span class="font-medium text-foreground">{source.title}</span>, {source.site}. {source.text}
          </span>
        </li>
      </ol>
    </div>
    """
  end
end
