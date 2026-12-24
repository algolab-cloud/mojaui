defmodule MojaUI.Examples.Icon.Buttons do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "In buttons")

  def description,
    do:
      dgettext(
        "examples",
        "A button sizes and spaces the icon. A button with an icon only needs a label."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap gap-2">
      <.button><.icon name="upload" />{dgettext("examples", "Upload")}</.button>
      <.button variant="outline"><.icon name="download" />{dgettext("examples", "Download")}</.button>
      <.button variant="outline" size="icon" label={dgettext("examples", "Settings")}><.icon name="settings" /></.button>
    </div>
    """
  end
end
