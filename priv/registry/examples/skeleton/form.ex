defmodule MojaUI.Examples.Skeleton.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Skeleton

  def title, do: dgettext("examples", "Form")

  def description,
    do: dgettext("examples", "Labels, inputs and a button before the form arrives.")

  @impl true
  def render(assigns) do
    ~H"""
    <div
      id={@id}
      class="grid w-full max-w-sm gap-6"
      role="status"
      aria-label={dgettext("examples", "Loading")}
    >
      <div :for={_ <- 1..2} class="grid gap-2">
        <.skeleton class="h-4 w-24" />
        <.skeleton class="h-9 w-full" />
      </div>
      <.skeleton class="h-9 w-24" />
    </div>
    """
  end
end
