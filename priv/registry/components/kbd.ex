defmodule MojaUI.Components.Kbd do
  @moduledoc """
  A key on the keyboard, as it is written in a hint or a menu.

  Class A: markup only, no JavaScript. `kbd/1` is one key, `kbd_group/1` is a
  combination of keys. Class strings are shadcn/ui new-york v4's, including the
  colours it takes inside a tooltip (`[data-slot=tooltip-content]`).

      Press <.kbd_group><.kbd>Ctrl</.kbd><.kbd>K</.kbd></.kbd_group> to search.

      <.kbd label="Command"><.icon name="command" class="size-3" /></.kbd>

  A key whose only content is an icon has no text for a screen reader, so give
  it `label`: it is read in place of the icon, and is hidden from sight. `icon/1`
  draws `size-4` unless told otherwise, so pass `class="size-3"` for the 12 px
  icon that shadcn's keys have.

  A `kbd_group` is itself a `<kbd>`, so the combination reads as one input, as
  HTML describes it.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "kbd"

  # `text-foreground/60` is the registry's `text-muted-foreground` with a little
  # more contrast: on `bg-muted`, the light theme's muted text is 4.34:1, under
  # the 4.5:1 that axe asks of 12 px text. It reads as the same grey.
  @kbd_class "pointer-events-none inline-flex h-5 w-fit min-w-5 items-center justify-center gap-1 " <>
               "rounded-sm bg-muted px-1 font-sans text-xs font-medium text-foreground/60 select-none " <>
               "[&_svg:not([class*='size-'])]:size-3 " <>
               "[[data-slot=tooltip-content]_&]:bg-background/20 " <>
               "[[data-slot=tooltip-content]_&]:text-background " <>
               "dark:[[data-slot=tooltip-content]_&]:bg-background/10"

  attr :label, :string,
    default: nil,
    doc:
      "Text for a screen reader, in place of an icon. Hidden from sight. " <>
        "Give it when the key shows only an icon."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The key: its name, a symbol or an icon."

  def kbd(assigns) do
    assigns = assign(assigns, :classes, cn([@kbd_class, assigns.class]))

    ~H"""
    <kbd data-slot="kbd" class={@classes} {@rest}>
      <span :if={@label} class="sr-only">{@label}</span>{render_slot(@inner_block)}
    </kbd>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "Two or more `kbd` keys."

  def kbd_group(assigns) do
    ~H"""
    <kbd data-slot="kbd-group" class={cn(["inline-flex items-center gap-1", @class])} {@rest}>
      {render_slot(@inner_block)}
    </kbd>
    """
  end
end
