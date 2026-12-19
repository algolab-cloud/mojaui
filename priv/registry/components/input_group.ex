defmodule MojaUI.Components.InputGroup do
  @moduledoc """
  A text field with icons, text or buttons inside its border.

  Class A: markup only, no JavaScript. The group is a `role="group"` box that
  draws the border, the radius and the focus ring, around a bare `input` or
  `textarea` and any number of addons. The field inside is the same `input` or
  `textarea` component as everywhere else, so `field`, `type` and the error
  wiring work as they do there.

      <.input_group>
        <.input_group_addon>
          <.icon name="search" />
        </.input_group_addon>
        <.input_group_input id="search" placeholder="Search" aria-label="Search" />
        <.input_group_addon align="inline-end">
          <.input_group_button size="sm">Go</.input_group_button>
        </.input_group_addon>
      </.input_group>

  The parts are shadcn's: `input_group/1`, `input_group_addon/1`,
  `input_group_button/1`, `input_group_text/1`, `input_group_input/1` and
  `input_group_textarea/1`. An addon's `align` is `inline-start` (the default),
  `inline-end`, `block-start` or `block-end`; the two block ones put the addon on
  its own row above or below a textarea.

  The group is the same box as `input` (`h-9 w-full rounded-md border border-input
  shadow-xs`), so it lines up with one in a column. It grows with a textarea or a
  block addon.

  Inside `<.field>`, spread the field's map on the input inside the group, and
  leave the group around it:

      <.field :let={c} field={@form[:website]} label="Website">
        <.input_group>
          <.input_group_addon><.input_group_text>https://</.input_group_text></.input_group_addon>
          <.input_group_input {c} />
        </.input_group>
      </.field>

  The group draws an error border while its field is `aria-invalid="true"`.

  Clicking an icon or text addon does not move focus to the field, because that
  takes a script. Put the field's label in front of it (`<.label for>`) or give
  the addon a `<label>` of its own when that matters.

  Focus: the group draws the text-field ring (an inset 1.5 px ring in the
  full-strength `--ring` colour) when the field inside has keyboard focus, and the
  field draws none of its own.

  ## Keyboard

  Pattern: none

  No keys of its own. The field's text editing keys apply, and a button inside is
  reached with `Tab`.
  """
  use MojaUI.Component

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.Textarea, only: [textarea: 1]

  @moja_ui_name "input_group"

  # The class strings of the shadcn/ui new-york v4 `input-group` registry item, in
  # order, with logical utilities (`ps-`, `pe-`, `ms-`, `me-`) for `pl-`, `pr-`,
  # `ml-`, `mr-`, and `rounded-xs` for `rounded-[calc(var(--radius)-5px)]` (the
  # nearest radius token, recorded in docs/decisions/M2-01-input-group-radius.md).
  # The focus classes are the text-field recipe, on the group instead of on the
  # field: `outline-none` with an inset ring at full opacity. The registry's
  # `data-slot="input-group-control"` marker is `data-slot="input"` and
  # `data-slot="textarea"` here, which the field components own.
  @group "group/input-group relative flex w-full items-center rounded-md border border-input " <>
           "shadow-xs transition-[color,box-shadow] outline-none dark:bg-input/30 " <>
           "h-9 min-w-0 has-[>textarea]:h-auto " <>
           "has-[>[data-align=inline-start]]:[&>input]:ps-2 " <>
           "has-[>[data-align=inline-end]]:[&>input]:pe-2 " <>
           "has-[>[data-align=block-start]]:h-auto has-[>[data-align=block-start]]:flex-col " <>
           "has-[>[data-align=block-start]]:[&>input]:pb-3 " <>
           "has-[>[data-align=block-end]]:h-auto has-[>[data-align=block-end]]:flex-col " <>
           "has-[>[data-align=block-end]]:[&>input]:pt-3 " <>
           "has-[>input:focus-visible,>textarea:focus-visible]:ring-[1.5px] " <>
           "has-[>input:focus-visible,>textarea:focus-visible]:ring-inset " <>
           "has-[>input:focus-visible,>textarea:focus-visible]:ring-ring " <>
           "has-[[data-slot][aria-invalid=true]]:border-destructive " <>
           "has-[[data-slot][aria-invalid=true]]:ring-destructive/20 " <>
           "has-[[data-slot][aria-invalid=true]:focus-visible]:ring-destructive " <>
           "dark:has-[[data-slot][aria-invalid=true]]:ring-destructive/40"

  @addon_base "flex h-auto cursor-text items-center justify-center gap-2 py-1.5 text-sm " <>
                "font-medium text-muted-foreground select-none " <>
                "group-data-[disabled=true]/input-group:opacity-50 " <>
                "[&>kbd]:rounded-xs [&>svg:not([class*='size-'])]:size-4"

  @addon_aligns %{
    "inline-start" => "order-first ps-3 has-[>button]:-ms-[0.45rem] has-[>kbd]:-ms-[0.35rem]",
    "inline-end" => "order-last pe-3 has-[>button]:-me-[0.45rem] has-[>kbd]:-me-[0.35rem]",
    "block-start" =>
      "order-first w-full justify-start px-3 pt-3 group-has-[>input]/input-group:pt-2.5 [.border-b]:pb-3",
    "block-end" =>
      "order-last w-full justify-start px-3 pb-3 group-has-[>input]/input-group:pb-2.5 [.border-t]:pt-3"
  }

  @button_size_classes %{
    "xs" => "h-6 gap-1 rounded-xs px-2 has-[>svg]:px-2 [&>svg:not([class*='size-'])]:size-3.5",
    "sm" => "h-8 gap-1.5 rounded-md px-2.5 has-[>svg]:px-2.5",
    "icon-xs" => "size-6 rounded-xs p-0 has-[>svg]:p-0",
    "icon-sm" => "size-8 p-0 has-[>svg]:p-0"
  }

  @addon_styles [
    base: @addon_base,
    variants: [align: @addon_aligns],
    defaults: [align: "inline-start"]
  ]

  @button_styles [
    base: "flex items-center gap-2 text-sm shadow-none",
    variants: [size: @button_size_classes],
    defaults: [size: "xs"]
  ]

  @input_control "flex-1 rounded-none border-0 bg-transparent shadow-none focus-visible:ring-0 " <>
                   "dark:bg-transparent"

  @textarea_control "flex-1 resize-none rounded-none border-0 bg-transparent py-3 shadow-none " <>
                      "focus-visible:ring-0 dark:bg-transparent"

  attr :disabled, :boolean,
    default: false,
    doc: "Dims the addons (`data-disabled=\"true\"`). Disable the field itself as well."

  attr :class, :any, default: nil, doc: "Merged after the base classes, so the caller wins."
  attr :rest, :global, doc: "Spread on the group. `role=\"group\"` is set; add `aria-label`."
  slot :inner_block, required: true

  def input_group(assigns) do
    assigns = assign(assigns, :classes, cn([@group, assigns.class]))

    ~H"""
    <div
      role="group"
      data-slot="input-group"
      data-disabled={@disabled && "true"}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :align, :string,
    default: "inline-start",
    values: ~w(inline-start inline-end block-start block-end),
    doc: "Where the addon sits: before or after the field, or above or below it."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def input_group_addon(assigns) do
    assigns =
      assign(
        assigns,
        :classes,
        cn([variants(@addon_styles, assigns), assigns.class])
      )

    ~H"""
    <div role="group" data-slot="input-group-addon" data-align={@align} class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :type, :string, default: "button", values: ~w(button submit reset)

  attr :variant, :string,
    default: "ghost",
    values: ~w(default destructive outline secondary ghost link)

  attr :size, :string, default: "xs", values: ~w(xs sm icon-xs icon-sm)
  attr :disabled, :boolean, default: false

  attr :label, :string,
    default: nil,
    doc: "The accessible name. Required for the icon sizes, which have no text."

  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(form name value formaction),
    doc: "Spread on the button: `phx-click`, `aria-*`."

  slot :inner_block, required: true

  def input_group_button(assigns) do
    assigns =
      assign(
        assigns,
        :classes,
        cn([variants(@button_styles, assigns), assigns.class])
      )

    ~H"""
    <.button
      type={@type}
      variant={@variant}
      size={@size}
      disabled={@disabled}
      label={@label}
      class={@classes}
      data-size={@size}
      {@rest}
    >
      {render_slot(@inner_block)}
    </.button>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def input_group_text(assigns) do
    assigns =
      assign(
        assigns,
        :classes,
        cn([
          "flex items-center gap-2 text-sm text-muted-foreground [&_svg]:pointer-events-none [&_svg:not([class*='size-'])]:size-4",
          assigns.class
        ])
      )

    ~H"""
    <span class={@classes} {@rest}>{render_slot(@inner_block)}</span>
    """
  end

  attr :id, :string, default: nil
  attr :name, :string
  attr :value, :any
  attr :field, Phoenix.HTML.FormField, doc: "A form field, as on `input`."
  attr :type, :string, default: "text", doc: "As on `input`."
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil

  attr :rest, :global,
    include:
      ~w(accept autocomplete form list max maxlength min minlength multiple pattern placeholder readonly required step)

  def input_group_input(assigns) do
    attrs =
      assigns
      |> Map.take([:id, :name, :value, :field, :type, :disabled])
      |> Map.merge(assigns.rest)
      |> Map.put(:class, cn([@input_control, assigns.class]))

    assigns = assign(assigns, :attrs, attrs)

    ~H"""
    <.input {@attrs} />
    """
  end

  attr :id, :string, default: nil
  attr :name, :string
  attr :value, :any
  attr :field, Phoenix.HTML.FormField, doc: "A form field, as on `textarea`."
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil

  attr :rest, :global,
    include:
      ~w(autocomplete cols form maxlength minlength placeholder readonly required rows wrap)

  def input_group_textarea(assigns) do
    attrs =
      assigns
      |> Map.take([:id, :name, :value, :field, :disabled])
      |> Map.merge(assigns.rest)
      |> Map.put(:class, cn([@textarea_control, assigns.class]))

    assigns = assign(assigns, :attrs, attrs)

    ~H"""
    <.textarea {@attrs} />
    """
  end
end
