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
      <dl>
        <div class="flex justify-between py-2">
          <dt>{dgettext("examples", "Goods")}</dt><dd class="tabular-nums">{"TZS 24,000"}</dd>
        </div>
        <.separator />
        <div class="flex justify-between py-2">
          <dt>{dgettext("examples", "Delivery")}</dt><dd class="tabular-nums">{"TZS 3,000"}</dd>
        </div>
        <.separator />
        <div class="flex justify-between py-2 font-medium">
          <dt>{dgettext("examples", "Total")}</dt><dd class="tabular-nums">{"TZS 27,000"}</dd>
        </div>
      </dl>
    </div>
    """
  end
end
