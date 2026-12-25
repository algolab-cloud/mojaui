defmodule MojaUI.Examples.Skeleton.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Skeleton

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The shapes mirror the content they stand for.")

  @impl true
  def render(assigns) do
    ~H"""
    <div
      id={@id}
      dir="rtl"
      lang="ar"
      class="flex items-center gap-4"
      role="status"
      aria-label="جارٍ التحميل"
    >
      <.skeleton class="size-10 rounded-full" />
      <div class="grid gap-2"><.skeleton class="h-4 w-48" /><.skeleton class="h-4 w-32" /></div>
    </div>
    """
  end
end
