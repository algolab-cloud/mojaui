defmodule MojaUI.Components.Kbd do
  @moduledoc """
  A key on the keyboard, as it is written in a hint or a menu.

  Markup only, no JavaScript. `kbd/1` is one key, `kbd_group/1` is a combination
  of keys. Class strings are shadcn/ui new-york v4's, including the colours it
  takes inside a tooltip (`[data-slot=tooltip-content]`).

      Press <.kbd_group><.kbd>Ctrl</.kbd><.kbd>K</.kbd></.kbd_group> to search.

      <.kbd label="Command"><.icon name="command" class="size-3" /></.kbd>

  A key whose only content is an icon has no text for a screen reader, so give
  it `label`: it is read in place of the icon, and is hidden from sight. `icon/1`
  draws `size-4` unless told otherwise, so pass `class="size-3"` for the 12 px
  icon that shadcn's keys have.

  A `kbd_group` is itself a `<kbd>`, so the combination reads as one input, as
  HTML describes it.

  `size` is `sm`, `default` or `lg`. `variant` is the surface: `outline` has a line,
  and `raised` looks like a key you can press. `pressed` shows the key held
  down, for a hint that answers what the person types: the server sets it, and a
  `raised` key sinks.

      <.kbd variant="raised" pressed={@key == "k"}>K</.kbd>

  `pressed` is only a look. It says nothing to a screen reader, who pressed the key.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "kbd"

  @kbd_class "pointer-events-none inline-flex h-5 w-fit min-w-5 items-center justify-center gap-1 " <>
               "rounded-xs bg-muted px-1 font-sans text-xs font-medium text-muted-foreground select-none " <>
               "[&_svg:not([class*='size-'])]:size-3 " <>
               "[[data-slot=tooltip-content]_&]:bg-background/20 " <>
               "[[data-slot=tooltip-content]_&]:text-background " <>
               "dark:[[data-slot=tooltip-content]_&]:bg-background/10"

  @sizes %{
    "sm" => "h-4.5 min-w-4.5 gap-0.5 px-1 text-[11px] [&_svg:not([class*='size-'])]:size-2.5",
    "default" => nil,
    "lg" => "h-7 min-w-7 rounded-sm px-2 text-sm [&_svg:not([class*='size-'])]:size-4"
  }

  @variants %{
    "default" => nil,
    "outline" => "border bg-transparent",
    "raised" =>
      "border border-b-2 bg-background transition-[translate,border-width,background-color] " <>
        "duration-(--motion-fast) ease-enter motion-reduce:transition-none"
  }

  @pressed %{
    "default" => "bg-foreground/15 text-foreground",
    "outline" => "border-foreground/40 bg-muted text-foreground",
    "raised" => "translate-y-px border-b bg-muted text-foreground"
  }

  attr :variant, :string,
    default: "default",
    values: ~w(default outline raised),
    doc: "The surface: a quiet fill, a line, or a key that stands up."

  attr :size, :string,
    default: "default",
    values: ~w(sm default lg),
    doc: "The height: 18, 20 or 28 px."

  attr :pressed, :boolean, default: false, doc: "Shows the key held down. Only a look."

  attr :label, :string,
    default: nil,
    doc:
      "Text for a screen reader, in place of an icon. Hidden from sight. " <>
        "Give it when the key shows only an icon."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The key: its name, a symbol or an icon."

  def kbd(assigns) do
    assigns =
      assign(
        assigns,
        :classes,
        cn([
          @kbd_class,
          fetch!(@variants, :variant, assigns.variant),
          fetch!(@sizes, :size, assigns.size),
          assigns.pressed && @pressed[assigns.variant],
          assigns.class
        ])
      )

    ~H"""
    <kbd data-slot="kbd" data-pressed={@pressed} class={@classes} {@rest}>
      <span :if={@label} class="sr-only">{@label}</span>{render_slot(@inner_block)}
    </kbd>
    """
  end

  defp fetch!(map, name, value) do
    case map do
      %{^value => class} ->
        class

      _ ->
        raise ArgumentError,
              "<.kbd> has no #{name} #{inspect(value)}; use one of #{inspect(Map.keys(map))}"
    end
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
