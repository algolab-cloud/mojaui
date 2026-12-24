defmodule MojaUI.Examples.Badge.WithSpinner do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Spinner

  def title, do: dgettext("examples", "With a spinner")

  def description,
    do: dgettext("examples", "For work that is still going on.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-3 p-6">
      <.badge>
        <.spinner class="size-3" label={dgettext("examples", "Syncing")} />{dgettext(
          "examples",
          "Syncing"
        )}
      </.badge>
      <.badge variant="secondary">
        <.spinner class="size-3" label={dgettext("examples", "Sending")} />{dgettext(
          "examples",
          "Sending"
        )}
      </.badge>
      <.badge variant="outline">
        <.spinner class="size-3" label={dgettext("examples", "Checking")} />{dgettext(
          "examples",
          "Checking"
        )}
      </.badge>
    </div>
    """
  end
end
