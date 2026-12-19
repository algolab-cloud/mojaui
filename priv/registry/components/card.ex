defmodule MojaUI.Components.Card do
  @moduledoc """
  A bordered surface that groups related content.

  Class A: markup only, no JavaScript. Seven parts, as in shadcn/ui new-york v4:
  `card/1`, `card_header/1`, `card_title/1`, `card_description/1`,
  `card_action/1`, `card_content/1` and `card_footer/1`. Use the ones you need.

      <.card class="w-96">
        <.card_header>
          <.card_title>Balance</.card_title>
          <.card_description>Outstanding on the account</.card_description>
          <.card_action><.button variant="link">Details</.button></.card_action>
        </.card_header>
        <.card_content>TZS 1,240,000</.card_content>
        <.card_footer class="gap-2">
          <.button>Pay</.button>
          <.button variant="outline">Statement</.button>
        </.card_footer>
      </.card>

  `card_action` sits at the end of the header, beside the title and the
  description. A card is `rounded-xl` with a border and `shadow-sm`; its padding
  is `py-6` on the card and `px-6` on each part, so a part you add yourself
  should use `px-6` to line up.

  The title is a `div`, as in shadcn. Where a heading level matters to the page,
  give it one: `<.card_title role="heading" aria-level="2">`.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "card"

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card(assigns) do
    ~H"""
    <div
      data-slot="card"
      class={
        cn([
          "flex flex-col gap-6 rounded-xl border bg-card py-6 text-card-foreground shadow-sm",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card_header(assigns) do
    ~H"""
    <div
      data-slot="card-header"
      class={
        cn([
          "@container/card-header grid auto-rows-min grid-rows-[auto_auto] items-start gap-2 px-6 " <>
            "has-data-[slot=card-action]:grid-cols-[1fr_auto] [.border-b]:pb-6",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card_title(assigns) do
    ~H"""
    <div data-slot="card-title" class={cn(["leading-none font-semibold", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card_description(assigns) do
    ~H"""
    <div data-slot="card-description" class={cn(["text-sm text-muted-foreground", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card_action(assigns) do
    ~H"""
    <div
      data-slot="card-action"
      class={cn(["col-start-2 row-span-2 row-start-1 self-start justify-self-end", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card_content(assigns) do
    ~H"""
    <div data-slot="card-content" class={cn(["px-6", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card_footer(assigns) do
    ~H"""
    <div
      data-slot="card-footer"
      class={cn(["flex items-center px-6 [.border-t]:pt-6", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end
end
