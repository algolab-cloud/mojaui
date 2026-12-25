defmodule MojaUI.Examples.ContextMenu.WithShortcuts do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ContextMenu

  def title, do: dgettext("examples", "Shortcuts and a destructive item")

  def description,
    do: dgettext("examples", "Shortcuts shown at the end of the items.")

  # Shortcut hints are key symbols, the same in every language, so they are
  # not translated.
  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.context_menu id="shortcuts-menu">
        <.context_menu_trigger
          id="shortcuts-menu-area"
          class="flex h-[150px] w-[300px] items-center justify-center rounded-md border border-dashed text-sm"
        >
          {dgettext("examples", "Right click here")}
        </.context_menu_trigger>
        <.context_menu_content class="w-56">
          <.context_menu_group>
            <.context_menu_label>{dgettext("examples", "Edit")}</.context_menu_label>
            <.context_menu_item>
              {dgettext("examples", "Cut")}
              <.context_menu_shortcut>{"⌘X"}</.context_menu_shortcut>
            </.context_menu_item>
            <.context_menu_item>
              {dgettext("examples", "Copy")}
              <.context_menu_shortcut>{"⌘C"}</.context_menu_shortcut>
            </.context_menu_item>
            <.context_menu_item>
              {dgettext("examples", "Paste")}
              <.context_menu_shortcut>{"⌘V"}</.context_menu_shortcut>
            </.context_menu_item>
          </.context_menu_group>
          <.context_menu_separator />
          <.context_menu_item variant="destructive">
            {dgettext("examples", "Delete")}
            <.context_menu_shortcut>{"⌫"}</.context_menu_shortcut>
          </.context_menu_item>
        </.context_menu_content>
      </.context_menu>
    </div>
    """
  end
end
