defmodule MojaUI.Examples.Menubar.Icons do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Menubar

  def title, do: dgettext("examples", "With icons")

  def description,
    do: dgettext("examples", "An icon before each item, and a destructive one last.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center">
      <.menubar id={"#{@id}-bar"} label={dgettext("examples", "Order actions")} class="w-fit">
        <.menubar_menu>
          <.menubar_trigger id={"#{@id}-order"}>{dgettext("examples", "Order")}</.menubar_trigger>
          <.menubar_content>
            <.menubar_item><.icon name="copy" />{dgettext("examples", "Duplicate")}</.menubar_item>
            <.menubar_item><.icon name="download" />{dgettext("examples", "Download")}</.menubar_item>
            <.menubar_separator />
            <.menubar_item variant="destructive">
              <.icon name="circle-x" />{dgettext("examples", "Cancel order")}
            </.menubar_item>
          </.menubar_content>
        </.menubar_menu>
      </.menubar>
    </div>
    """
  end
end
