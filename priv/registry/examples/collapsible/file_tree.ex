defmodule MojaUI.Examples.Collapsible.FileTree do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Collapsible
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "File tree")

  def description,
    do: dgettext("examples", "Folders that open one inside another.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs p-6">
      <.collapsible id="collapsible-tree-lib" open class="group">
        <.collapsible_trigger class="flex w-full items-center gap-2 rounded-md px-2 py-1 text-sm hover:bg-accent">
          <.icon
            name="chevron-right"
            class="transition-transform group-open:rotate-90 rtl:-scale-x-100"
          />{"lib"}
        </.collapsible_trigger>
        <.collapsible_content class="ms-4 border-s ps-2">
          <.collapsible id="collapsible-tree-web" class="group/web">
            <.collapsible_trigger class="flex w-full items-center gap-2 rounded-md px-2 py-1 text-sm hover:bg-accent">
              <.icon
                name="chevron-right"
                class="transition-transform group-open/web:rotate-90 rtl:-scale-x-100"
              />{"web"}
            </.collapsible_trigger>
            <.collapsible_content class="ms-4 border-s ps-2">
              <p class="flex items-center gap-2 px-2 py-1 text-sm">
                <.icon name="file-text" />{"router.ex"}
              </p>
            </.collapsible_content>
          </.collapsible>
          <p class="flex items-center gap-2 px-2 py-1 text-sm">
            <.icon name="file-text" />{"app.ex"}
          </p>
        </.collapsible_content>
      </.collapsible>
    </div>
    """
  end
end
