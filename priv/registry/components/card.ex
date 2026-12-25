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
  description. A card is `rounded-xl` with a border and `shadow-sm`.

  One variable, `--card-spacing`, is the space above, below, between and beside
  the parts: 1.5rem, or 1rem with `size="sm"`. Set your own with
  `class="[--card-spacing:1.25rem]"`. A part you add yourself lines up with
  `px-(--card-spacing)`, and `-mx-(--card-spacing)` takes something inside a part
  to the card's edges.

  The title is a `div`, as in shadcn. Where a heading level matters to the page,
  give it one: `<.card_title role="heading" aria-level="2">`.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "card"

  attr :size, :string,
    default: "default",
    values: ~w(default sm),
    doc: "`sm`: less space and a smaller title, for a dense page."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card(assigns) do
    ~H"""
    <div
      data-slot="card"
      data-size={@size}
      class={
        cn([
          "group/card flex flex-col gap-[var(--card-spacing)] rounded-xl border bg-card " <>
            "py-[var(--card-spacing)] text-card-foreground shadow-sm",
          if(@size == "sm", do: "[--card-spacing:1rem]", else: "[--card-spacing:1.5rem]"),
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
          "@container/card-header grid auto-rows-min grid-rows-[auto_auto] items-start gap-2 px-[var(--card-spacing)] " <>
            "has-data-[slot=card-action]:grid-cols-[1fr_auto] [.border-b]:pb-[var(--card-spacing)]",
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
    <div
      data-slot="card-title"
      class={cn(["leading-none font-semibold group-data-[size=sm]/card:text-sm", @class])}
      {@rest}
    >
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
    <div data-slot="card-content" class={cn(["px-[var(--card-spacing)]", @class])} {@rest}>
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
      class={
        cn([
          "flex items-center px-[var(--card-spacing)] [.border-t]:pt-[var(--card-spacing)]",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end
end
