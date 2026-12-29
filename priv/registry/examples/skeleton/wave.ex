defmodule MojaUI.Examples.Skeleton.Wave do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Skeleton

  def title, do: dgettext("examples", "A light that crosses")

  def description,
    do: dgettext("examples", "The wave and the still block, beside the usual pulse.")

  @impl true
  def render(assigns) do
    ~H"""
    <div
      id={@id}
      class="grid w-full max-w-sm gap-6"
      role="status"
      aria-label={dgettext("examples", "Loading")}
    >
      <div :for={kind <- ~w(pulse wave none)} class="flex items-center gap-4">
        <.skeleton animation={kind} class="size-12 shrink-0 rounded-full" />
        <div class="grid flex-1 gap-2">
          <.skeleton animation={kind} class="h-4 w-full" />
          <.skeleton animation={kind} class="h-4 w-3/4" />
        </div>
      </div>
    </div>
    """
  end
end
