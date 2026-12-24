defmodule MojaUI.Examples.Spinner.Badge do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Spinner

  def title, do: dgettext("examples", "Badge")

  def description,
    do: dgettext("examples", "A small spinner inside a badge for work in progress.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap gap-3">
      <.badge><.spinner size="sm" />{dgettext("examples", "Syncing")}</.badge>
      <.badge variant="secondary"><.spinner size="sm" />{dgettext("examples", "Checking")}</.badge>
      <.badge variant="outline"><.spinner size="sm" />{dgettext("examples", "Waiting")}</.badge>
    </div>
    """
  end
end
