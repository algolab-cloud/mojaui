defmodule MojaUI.Examples.Separator.List do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Separator

  def title, do: dgettext("examples", "In a list")

  def description,
    do: dgettext("examples", "Lines between the rows of a short summary.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm text-sm">
      <div>
        <div class="flex justify-between py-2">
          <span>{dgettext("examples", "Goods")}</span><span class="tabular-nums">{"TZS 24,000"}</span>
        </div>
        <.separator />
        <div class="flex justify-between py-2">
          <span>{dgettext("examples", "Delivery")}</span><span class="tabular-nums">{"TZS 3,000"}</span>
        </div>
        <.separator />
        <div class="flex justify-between py-2 font-medium">
          <span>{dgettext("examples", "Total")}</span><span class="tabular-nums">{"TZS 27,000"}</span>
        </div>
      </div>
    </div>
    """
  end
end
