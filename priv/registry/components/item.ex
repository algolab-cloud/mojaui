defmodule MojaUI.Components.Item do
  @moduledoc """
  A row that shows one thing: a file, a person, a setting, a notification.

  Markup only, no JavaScript. shadcn/ui new-york v4's `item` and its parts. An
  item is a flexible row with an optional media tile, a title and description,
  and actions at the end.

      <.item_group>
        <.item variant="outline">
          <.item_media variant="icon"><.icon name="bell" /></.item_media>
          <.item_content>
            <.item_title>Notifications</.item_title>
            <.item_description>Choose what we tell you about.</.item_description>
          </.item_content>
          <.item_actions><.button size="sm" variant="outline">Open</.button></.item_actions>
        </.item>
        <.item_separator />
        <.item navigate="/billing">…</.item>
      </.item_group>

  ## Links

  `navigate`, `patch` or `href` makes the whole item a link, as on
  `Phoenix.Component.link/1`: the same classes on an `<a>`, which dims on hover
  (`hover:bg-accent/50`). A link item should not hold another link or a button.
  shadcn does this with `asChild`.

  `hover="lift"` raises the row a little, and `hover="nudge"` moves the arrow at its end:

      <.item navigate="/billing" hover="nudge">
        <.item_content>…</.item_content>
        <.item_actions><.icon name="chevron-right" class="rtl:-scale-x-100" /></.item_actions>
      </.item>

  ## Lists

  `item_group` is a plain container. shadcn gives it `role="list"`, but a list
  may contain only `listitem`s, and an item is a `div` or a link, which axe
  reports as a broken list. To announce a list, put `role="list"` on the group
  and wrap every item in an element with `role="listitem"` (do not put the role
  on a link item: it would replace the link).

  ## Keyboard

  Pattern: none

  No keys of its own. A plain item is not focusable; a link item is a link, and
  its actions are buttons or links, so `Tab` and `Enter` work as usual.
  """
  use MojaUI.Component

  @moja_ui_name "item"
  @default_size MojaUI.default(:size, "default")

  # The class strings of the shadcn/ui new-york v4 `item` registry item, in
  # order. Removed on purpose (CONVENTIONS.md, "Focus"): `outline-none`,
  # `focus-visible:border-ring`, `focus-visible:ring-[3px]` and
  # `focus-visible:ring-ring/50`; `moja_ui.css` draws one outline for every
  # `:focus-visible` element. `[a]:hover:bg-accent/50` is written as
  # `hover:bg-accent/50` on the link only, so no selector has to guess.
  @styles [
    base:
      "group/item flex flex-wrap items-center rounded-md border border-transparent text-sm " <>
        "transition-colors duration-(--motion-fast)",
    variants: [
      variant: %{
        "default" => "bg-transparent",
        "outline" => "border-border",
        "muted" => "bg-muted/50"
      },
      size: %{
        "default" => "gap-4 p-4",
        "sm" => "gap-2.5 px-4 py-3"
      },
      # The movement itself is `data-hover` in `moja_ui.css`.
      hover: %{
        "none" => "",
        "lift" =>
          "[--lift:2px] transition-[translate,box-shadow,color,background-color] " <>
            "duration-(--motion-base) ease-enter hover:shadow-sm focus-visible:shadow-sm " <>
            "has-[:focus-visible]:shadow-sm",
        "nudge" => ""
      }
    ],
    defaults: [variant: "default", size: @default_size, hover: "none"]
  ]

  @media_styles [
    base:
      "flex shrink-0 items-center justify-center gap-2 " <>
        "group-has-[[data-slot=item-description]]/item:translate-y-0.5 " <>
        "group-has-[[data-slot=item-description]]/item:self-start [&_svg]:pointer-events-none",
    variants: [
      variant: %{
        "default" => "bg-transparent",
        "icon" => "size-8 rounded-sm border bg-muted [&_svg:not([class*='size-'])]:size-4",
        "image" => "size-10 overflow-hidden rounded-sm [&_img]:size-full [&_img]:object-cover"
      }
    ],
    defaults: [variant: "default"]
  ]

  attr :variant, :string, default: "default", values: ~w(default outline muted)

  attr :size, :string,
    default: @default_size,
    values: ~w(default sm),
    doc: "`default` is `p-4`; `sm` is `px-4 py-3`."

  attr :hover, :string,
    default: "none",
    values: ~w(none lift nudge),
    doc: "Movement under the pointer: the row goes up a little, or the arrow at its end moves."

  attr :navigate, :string,
    default: nil,
    doc: "Makes the item a link that navigates (a new LiveView)."

  attr :patch, :string,
    default: nil,
    doc: "Makes the item a link that patches the current LiveView."

  attr :href, :string, default: nil, doc: "Makes the item a plain link."
  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(download target rel hreflang referrerpolicy method csrf_token replace),
    doc: "Spread on the item or the link: `id`, `phx-click`, `aria-*`, `target`."

  slot :inner_block, required: true

  def item(assigns) do
    link_attrs =
      for {key, value} <- [navigate: assigns.navigate, patch: assigns.patch, href: assigns.href],
          value != nil,
          do: {key, value}

    assigns =
      assigns
      |> assign(
        :classes,
        cn([variants(@styles, assigns), link_attrs != [] && "hover:bg-accent/50", assigns.class])
      )
      |> assign(:link_attrs, link_attrs)
      |> assign(:hover, assigns.hover != "none" && assigns.hover)

    markup(assigns)
  end

  defp markup(%{link_attrs: [_ | _]} = assigns) do
    ~H"""
    <.link
      {@link_attrs}
      class={@classes}
      data-slot="item"
      data-variant={@variant}
      data-size={@size}
      data-hover={@hover}
      {@rest}
    >
      {render_slot(@inner_block)}
    </.link>
    """
  end

  defp markup(assigns) do
    ~H"""
    <div
      class={@classes}
      data-slot="item"
      data-variant={@variant}
      data-size={@size}
      data-hover={@hover}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :variant, :string, default: "default", values: ~w(default icon image)
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "An icon or an `img`."

  def item_media(assigns) do
    assigns = assign(assigns, :classes, cn([variants(@media_styles, assigns), assigns.class]))

    ~H"""
    <div data-slot="item-media" data-variant={@variant} class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "An `item_title` and an `item_description`."

  def item_content(assigns) do
    ~H"""
    <div
      data-slot="item-content"
      class={cn(["flex flex-1 flex-col gap-1 [&+[data-slot=item-content]]:flex-none", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def item_title(assigns) do
    ~H"""
    <div
      data-slot="item-title"
      class={cn(["flex w-fit items-center gap-2 text-sm leading-snug font-medium", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def item_description(assigns) do
    ~H"""
    <p
      data-slot="item-description"
      class={
        cn([
          "line-clamp-2 text-sm leading-normal font-normal text-balance text-muted-foreground " <>
            "[&>a]:underline [&>a]:underline-offset-4 [&>a:hover]:text-primary",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </p>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "Buttons or links at the end of the row."

  def item_actions(assigns) do
    ~H"""
    <div data-slot="item-actions" class={cn(["flex items-center gap-2", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def item_header(assigns) do
    ~H"""
    <div
      data-slot="item-header"
      class={cn(["flex basis-full items-center justify-between gap-2", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def item_footer(assigns) do
    ~H"""
    <div
      data-slot="item-footer"
      class={cn(["flex basis-full items-center justify-between gap-2", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The items and separators."

  def item_group(assigns) do
    ~H"""
    <div data-slot="item-group" class={cn(["group/item-group flex flex-col", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc "A thin line between two items. Decorative: it has `role=\"none\"`."
  attr :class, :any, default: nil
  attr :rest, :global

  def item_separator(assigns) do
    ~H"""
    <div
      role="none"
      data-slot="item-separator"
      data-orientation="horizontal"
      class={cn(["my-0 h-px w-full shrink-0 bg-border", @class])}
      {@rest}
    />
    """
  end
end
