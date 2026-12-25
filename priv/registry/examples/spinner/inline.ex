defmodule MojaUI.Examples.Spinner.Inline do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.Spinner

  def title, do: dgettext("examples", "In context")

  def description,
    do: dgettext("examples", "A spinner beside the words it belongs to.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-6 p-6">
      <div class="flex items-center gap-2 text-sm text-muted-foreground">
        <.spinner label={dgettext("examples", "Searching")} />
        <span aria-hidden="true">{dgettext("examples", "Searching")}</span>
      </div>
      <.button disabled variant="secondary">
        <.spinner label={dgettext("examples", "Saving")} />{dgettext("examples", "Saving")}
      </.button>
      <.badge variant="outline">
        <.spinner size="sm" label={dgettext("examples", "Syncing")} />{dgettext("examples", "Syncing")}
      </.badge>
    </div>
    """
  end
end
