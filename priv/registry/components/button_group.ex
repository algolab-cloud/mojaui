defmodule MojaUI.Components.ButtonGroup do
  @moduledoc """
  Buttons, inputs and text joined into one control.

  Class A: markup only, no JavaScript. The group is a `role="group"` that merges
  the borders and the radii of its children: every child but the first loses its
  start edge's radius and border, every child but the last loses its end edge's
  radius, so only the outer corners stay round.

      <.button_group label="Page actions">
        <.button variant="outline">Archive</.button>
        <.button variant="outline">Report</.button>
        <.button_group_separator />
        <.button variant="outline">Snooze</.button>
      </.button_group>

  `orientation="vertical"` stacks them. A group inside a group is spaced by a
  gap (a split button beside another). An `<input>` among the children takes the
  free width. A `dropdown_menu` among the children is merged too: its button
  loses the same radius and border as a direct child's would.

  `label` is the group's accessible name (`aria-label`); give one whenever the
  buttons need a shared context ("Text formatting").

  `button_group_text/1` is a bordered label (a unit, a protocol) and
  `button_group_separator/1` a divider that is visible between two buttons
  without a border of their own.

  ## Keyboard

  Pattern: none

  No keys of its own. Each button, input and menu in the group keeps its own;
  `Tab` moves through them in order.
  """
  use MojaUI.Component

  @moja_ui_name "button_group"

  # The class strings of the shadcn/ui new-york v4 `button-group` registry item,
  # with logical utilities (`rounded-s-none`, `border-s-0`, `rounded-e-none`)
  # for `rounded-l-none`, `border-l-0` and `rounded-r-none`. Dropped: the rule
  # for Radix's hidden native `<select>`, which our select does not render.
  # Added: the same rules for the button inside a `dropdown_menu` child, whose
  # wrapper sits between the group and the button.
  @base "flex w-fit items-stretch has-[>[data-slot=button-group]]:gap-2 " <>
          "[&>*]:focus-visible:relative [&>*]:focus-visible:z-10 " <>
          "[&>[data-slot=select-trigger]:not([class*='w-'])]:w-fit [&>input]:flex-1"

  @horizontal "[&>*:not(:first-child)]:rounded-s-none [&>*:not(:first-child)]:border-s-0 " <>
                "[&>*:not(:last-child)]:rounded-e-none " <>
                "[&>[data-slot=dropdown-menu]:not(:first-child)_[data-slot=dropdown-menu-trigger]_button]:rounded-s-none " <>
                "[&>[data-slot=dropdown-menu]:not(:first-child)_[data-slot=dropdown-menu-trigger]_button]:border-s-0 " <>
                "[&>[data-slot=dropdown-menu]:not(:last-child)_[data-slot=dropdown-menu-trigger]_button]:rounded-e-none"

  @vertical "flex-col [&>*:not(:first-child)]:rounded-t-none [&>*:not(:first-child)]:border-t-0 " <>
              "[&>*:not(:last-child)]:rounded-b-none " <>
              "[&>[data-slot=dropdown-menu]:not(:first-child)_[data-slot=dropdown-menu-trigger]_button]:rounded-t-none " <>
              "[&>[data-slot=dropdown-menu]:not(:first-child)_[data-slot=dropdown-menu-trigger]_button]:border-t-0 " <>
              "[&>[data-slot=dropdown-menu]:not(:last-child)_[data-slot=dropdown-menu-trigger]_button]:rounded-b-none"

  @styles [
    base: @base,
    variants: [orientation: %{"horizontal" => @horizontal, "vertical" => @vertical}],
    defaults: [orientation: "horizontal"]
  ]

  @doc """
  The classes of a group of an orientation, as one merged string.

      button_group_variants(orientation: "vertical")

  `nil` or a missing key takes `horizontal`. An unknown value raises
  `ArgumentError`.
  """
  @spec button_group_variants(keyword() | map()) :: String.t()
  def button_group_variants(opts \\ []), do: variants(@styles, opts)

  attr :orientation, :string, default: "horizontal", values: ~w(horizontal vertical)

  attr :label, :string,
    default: nil,
    doc: "The group's accessible name (`aria-label`). Recommended."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def button_group(assigns) do
    assigns = assign(assigns, :classes, cn([variants(@styles, assigns), assigns.class]))

    ~H"""
    <div
      role="group"
      aria-label={@label}
      data-slot="button-group"
      data-orientation={@orientation}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def button_group_text(assigns) do
    ~H"""
    <div
      data-slot="button-group-text"
      class={
        cn([
          "flex items-center gap-2 rounded-md border bg-muted px-4 text-sm font-medium shadow-xs " <>
            "[&_svg]:pointer-events-none [&_svg:not([class*='size-'])]:size-4",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :orientation, :string,
    default: "vertical",
    values: ~w(horizontal vertical),
    doc: "The line's direction. A vertical line sits between buttons of a horizontal group."

  attr :class, :any, default: nil
  attr :rest, :global

  def button_group_separator(assigns) do
    ~H"""
    <div
      role="separator"
      aria-orientation={@orientation}
      data-slot="button-group-separator"
      data-orientation={@orientation}
      class={
        cn([
          "relative m-0! shrink-0 self-stretch bg-input " <>
            "data-[orientation=horizontal]:h-px data-[orientation=horizontal]:w-full " <>
            "data-[orientation=vertical]:h-auto data-[orientation=vertical]:w-px",
          @class
        ])
      }
      {@rest}
    />
    """
  end
end
