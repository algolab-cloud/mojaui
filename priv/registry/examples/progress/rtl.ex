defmodule MojaUI.Examples.Progress.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Progress

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The bar fills from the right.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="grid w-full max-w-sm gap-2">
      <p class="text-sm">{"جارٍ الرفع"}</p>
      <.progress id={"#{@id}-bar"} value={66} label="جارٍ الرفع" />
    </div>
    """
  end
end
