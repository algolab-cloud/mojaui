defmodule MojaUI.Examples.Tooltip.IconButton do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Tooltip
  import MojaUI.Components.Button

  @impl true
  def title, do: dgettext("examples", "Icon buttons")

  @impl true
  def description,
    do: dgettext("examples", "The usual place: a button with only an icon.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center justify-center gap-2 p-16">
      <%!-- The button's label and the tooltip say the same thing, so the
            tooltip is the name (type="label"): a screen reader hears it once. --%>
      <.tooltip :for={{name, label} <- buttons()} id={"icon-button-#{name}"} type="label">
        <.tooltip_trigger>
          <.button variant="outline" size="icon" label={label}>
            <.icon name={name} />
          </.button>
        </.tooltip_trigger>
        <.tooltip_content>{label}</.tooltip_content>
      </.tooltip>
    </div>
    """
  end

  defp buttons do
    [
      {"plus", dgettext("examples", "Add item")},
      {"copy", dgettext("examples", "Copy link")},
      {"search", dgettext("examples", "Search the library")}
    ]
  end
end
