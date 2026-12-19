defmodule MojaUI.Components.Empty do
  @moduledoc """
  What a list, a table or a page shows when there is nothing to show yet.

  Class A: markup only, no JavaScript. shadcn/ui new-york v4's `empty` parts: a
  dashed frame with an optional media tile, a title, a line of text and the
  actions that get the person out of the empty state.

      <.empty>
        <.empty_header>
          <.empty_media variant="icon"><.icon name="inbox" class="size-6" /></.empty_media>
          <.empty_title>No messages yet</.empty_title>
          <.empty_description>New messages will show up here.</.empty_description>
        </.empty_header>
        <.empty_content>
          <.button>Write a message</.button>
        </.empty_content>
      </.empty>

  `empty_description` is the line under the title, the `description` of the plan
  (CONVENTIONS.md 5.1), written as the part's content as in `card_description`
  and `dialog_description`. Pass the text through `dgettext`. Links in it are
  underlined.

  `empty_media` has two variants: `default` (no background, for an illustration
  or an avatar group) and `icon`, a `size-10` tile with `rounded-lg bg-muted`
  that sizes an icon inside it to `size-6`. `icon/1` draws `size-4` unless told
  otherwise, which that rule leaves alone, so pass `class="size-6"` to the icon.
  An icon on its own is decorative (`aria-hidden`), so the title carries the
  meaning.

  `empty_title` is a `div`, as in shadcn, not a heading: the page decides the
  heading level. Wrap it or pass `role="heading" aria-level="2"` where a heading
  is wanted.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable; the actions inside it are.
  """
  use MojaUI.Component

  @moja_ui_name "empty"

  @media_variants ~w(default icon)

  @media_styles [
    base:
      "mb-2 flex shrink-0 items-center justify-center [&_svg]:pointer-events-none [&_svg]:shrink-0",
    variants: [
      variant: %{
        "default" => "bg-transparent",
        "icon" =>
          "flex size-10 shrink-0 items-center justify-center rounded-lg bg-muted text-foreground " <>
            "[&_svg:not([class*='size-'])]:size-6"
      }
    ],
    defaults: [variant: "default"]
  ]

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def empty(assigns) do
    ~H"""
    <div
      data-slot="empty"
      class={
        cn([
          "flex min-w-0 flex-1 flex-col items-center justify-center gap-6 rounded-lg border-dashed p-6 text-center text-balance md:p-12",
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
  slot :inner_block, required: true, doc: "The media, the title and the description."

  def empty_header(assigns) do
    ~H"""
    <div
      data-slot="empty-header"
      class={cn(["flex max-w-sm flex-col items-center gap-2 text-center", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :variant, :string, default: "default", values: @media_variants

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "An icon, an image or an avatar group."

  def empty_media(assigns) do
    assigns = assign(assigns, :classes, cn([variants(@media_styles, assigns), assigns.class]))

    ~H"""
    <div data-slot="empty-icon" data-variant={@variant} class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def empty_title(assigns) do
    ~H"""
    <div data-slot="empty-title" class={cn(["text-lg font-medium tracking-tight", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The line under the title. Links in it are underlined."

  def empty_description(assigns) do
    ~H"""
    <div
      data-slot="empty-description"
      class={
        cn([
          "text-sm/relaxed text-muted-foreground [&>a]:underline [&>a]:underline-offset-4 [&>a:hover]:text-primary",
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
  slot :inner_block, required: true, doc: "The actions, such as a button or a link."

  def empty_content(assigns) do
    ~H"""
    <div
      data-slot="empty-content"
      class={
        cn([
          "flex w-full max-w-sm min-w-0 flex-col items-center gap-4 text-sm text-balance",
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
