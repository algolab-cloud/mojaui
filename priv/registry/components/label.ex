defmodule MojaUI.Components.Label do
  @moduledoc """
  The text that names a form control.

  Class A: markup only, no JavaScript. It renders a native `<label>`, so
  clicking it focuses the control it is `for`, and a screen reader announces it
  with the control. It names no APG pattern.

  Put the control's `id` in `for`. A control that is inside the label needs no
  `for`. Inside `<.field>` the label is drawn for you.

  A label dims itself next to a disabled control: give the control the
  `peer` class and put the label after it, or wrap both in an element with
  `data-disabled="true"` and the `group` class.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable; activating it moves focus to its
  control.
  """
  use MojaUI.Component

  @moja_ui_name "label"

  @base "flex items-center gap-2 text-sm leading-none font-medium select-none " <>
          "group-data-[disabled=true]:pointer-events-none group-data-[disabled=true]:opacity-50 " <>
          "peer-disabled:cursor-not-allowed peer-disabled:opacity-50"

  attr :for, :string,
    default: nil,
    doc: "The `id` of the control this label names."

  attr :class, :any, default: nil, doc: "Merged after the base classes, so the caller wins."

  attr :rest, :global, doc: "Spread on the `label`. `data-slot` defaults to `\"label\"`."

  slot :inner_block, required: true

  def label(assigns) do
    assigns =
      assigns
      |> assign(:rest, Map.put_new(assigns.rest, :"data-slot", "label"))
      |> assign(:classes, cn([@base, assigns.class]))

    ~H"""
    <label for={@for} class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </label>
    """
  end
end
