defmodule MojaUI.Examples.Rating.Readonly do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Rating

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Show a rating")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A score that is only shown.")

  @impl true
  def render(assigns) do
    ~H"""
    <dl
      id={@id}
      class="grid w-full max-w-sm grid-cols-[1fr_auto] items-center gap-x-4 gap-y-2 text-sm"
    >
      <dt>{dgettext("examples", "The room")}</dt>
      <dd class="flex items-center gap-2">
        <.rating value={4.5} readonly label={dgettext("examples", "The room")} />
        <span class="w-6 tabular-nums text-muted-foreground">4.5</span>
      </dd>
      <dt>{dgettext("examples", "The food")}</dt>
      <dd class="flex items-center gap-2">
        <.rating value={3.3} readonly label={dgettext("examples", "The food")} />
        <span class="w-6 tabular-nums text-muted-foreground">3.3</span>
      </dd>
      <dt>{dgettext("examples", "Parking")}</dt>
      <dd class="flex items-center gap-2">
        <.rating value={nil} readonly label={dgettext("examples", "Parking")} />
        <span class="w-6 text-muted-foreground">–</span>
      </dd>
    </dl>
    """
  end
end
