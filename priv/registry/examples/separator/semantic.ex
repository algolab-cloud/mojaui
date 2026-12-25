defmodule MojaUI.Examples.Separator.Semantic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Separator

  def title, do: dgettext("examples", "Not decorative")

  def description,
    do: dgettext("examples", "A separator that screen readers announce.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-sm flex-col gap-4 p-6 text-sm">
      <p>{dgettext("examples", "Settings")}</p>
      <.separator decorative={false} />
      <p>{dgettext("examples", "Account")}</p>
      <div class="flex h-5 items-center gap-4">
        <span>{dgettext("examples", "Profile")}</span>
        <.separator decorative={false} orientation="vertical" />
        <span>{dgettext("examples", "Security")}</span>
      </div>
    </div>
    """
  end
end
