defmodule MojaUI.Examples.Breadcrumb.Trail do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Breadcrumb

  def title, do: dgettext("examples", "From a list, folded")

  def description,
    do:
      dgettext(
        "examples",
        "The middle of a long path folds. Press the dots and it opens in place."
      )

  defp items do
    [
      %{label: dgettext("examples", "Home"), href: "#home"},
      %{label: dgettext("examples", "Reports"), href: "#reports"},
      %{label: dgettext("examples", "Sales"), href: "#sales"},
      %{label: dgettext("examples", "Northern region"), href: "#north"},
      %{label: dgettext("examples", "Orders by month")}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid gap-6">
      <.breadcrumb_trail id={"#{@id}-long"} max={3} items={items()} />
      <.breadcrumb_trail
        id={"#{@id}-short"}
        label={dgettext("examples", "Reports")}
        separator="slash"
        items={Enum.take(items(), 3)}
      />
    </div>
    """
  end
end
