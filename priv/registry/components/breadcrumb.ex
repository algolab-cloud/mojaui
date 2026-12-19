defmodule MojaUI.Components.Breadcrumb do
  @moduledoc """
  The path to the current page, as a list of links.

  Class A: markup only, no JavaScript. Put the parts together as in shadcn/ui
  new-york v4:

      <.breadcrumb>
        <.breadcrumb_list>
          <.breadcrumb_item><.breadcrumb_link navigate="/">Home</.breadcrumb_link></.breadcrumb_item>
          <.breadcrumb_separator />
          <.breadcrumb_item>
            <.breadcrumb_link navigate="/components">Components</.breadcrumb_link>
          </.breadcrumb_item>
          <.breadcrumb_separator />
          <.breadcrumb_item><.breadcrumb_page>Breadcrumb</.breadcrumb_page></.breadcrumb_item>
        </.breadcrumb_list>
      </.breadcrumb>

  The `<nav>` is named "Breadcrumb" (`label` changes it). The current page is
  `breadcrumb_page`, which carries `aria-current="page"` and is not a link to
  follow. A separator is a list item with `role="presentation"` and
  `aria-hidden="true"`; it draws a Lucide `chevron-right` (flipped in a
  right-to-left page) unless you give it your own content.

  `breadcrumb_ellipsis` stands for the levels you left out. It draws a Lucide
  `ellipsis` and a hidden "More". Put it inside a `dropdown_menu` trigger to let
  people reach those levels.

  ## Keyboard

  Pattern: Breadcrumb

  | Key | Action |
  |---|---|
  | `Tab` | Moves to the next link in the path. The current page is not focusable |
  | `Enter` | Follows the focused link |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "breadcrumb"

  @doc "The `<nav>` that wraps the path."
  attr :label, :string,
    default: nil,
    doc: "The accessible name of the `<nav>`. Defaults to the translated word for \"Breadcrumb\"."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def breadcrumb(assigns) do
    ~H"""
    <nav
      aria-label={@label || dgettext("moja_ui", "Breadcrumb")}
      data-slot="breadcrumb"
      class={cn([@class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </nav>
    """
  end

  @doc "The ordered list of items and separators."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def breadcrumb_list(assigns) do
    ~H"""
    <ol
      data-slot="breadcrumb-list"
      class={
        cn([
          "flex flex-wrap items-center gap-1.5 text-sm break-words text-muted-foreground sm:gap-2.5",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </ol>
    """
  end

  @doc "One level of the path: a link, the current page, or an ellipsis."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def breadcrumb_item(assigns) do
    ~H"""
    <li data-slot="breadcrumb-item" class={cn(["inline-flex items-center gap-1.5", @class])} {@rest}>
      {render_slot(@inner_block)}
    </li>
    """
  end

  @doc """
  A link to an earlier level. `navigate`, `patch` and `href` work as on
  `Phoenix.Component.link/1`.
  """
  attr :navigate, :string, default: nil, doc: "Renders a link that navigates (a new LiveView)."
  attr :patch, :string, default: nil, doc: "Renders a link that patches the current LiveView."
  attr :href, :string, default: nil, doc: "Renders a plain link."
  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(download target rel hreflang referrerpolicy method csrf_token replace),
    doc: "Spread on the link: `phx-click`, `target`, `aria-*`."

  slot :inner_block, required: true

  def breadcrumb_link(assigns) do
    assigns =
      assign(
        assigns,
        :link_attrs,
        for(
          {key, value} <- [navigate: assigns.navigate, patch: assigns.patch, href: assigns.href],
          value != nil,
          do: {key, value}
        )
      )

    ~H"""
    <.link
      {@link_attrs}
      data-slot="breadcrumb-link"
      class={cn(["transition-colors hover:text-foreground", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </.link>
    """
  end

  @doc "The current page: text with `aria-current=\"page\"`, not a link to follow."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def breadcrumb_page(assigns) do
    ~H"""
    <span
      data-slot="breadcrumb-page"
      role="link"
      aria-disabled="true"
      aria-current="page"
      class={cn(["font-normal text-foreground", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </span>
    """
  end

  @doc """
  The mark between two items. With no content it draws a Lucide `chevron-right`,
  flipped in a right-to-left page. Pass your own icon to change it.
  """
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block

  def breadcrumb_separator(assigns) do
    ~H"""
    <li
      data-slot="breadcrumb-separator"
      role="presentation"
      aria-hidden="true"
      class={cn(["[&>svg]:size-3.5", @class])}
      {@rest}
    >
      <%= if @inner_block == [] do %>
        <.icon name="chevron-right" class="rtl:-scale-x-100" />
      <% else %>
        {render_slot(@inner_block)}
      <% end %>
    </li>
    """
  end

  @doc """
  Stands for the levels that were left out. Pass `label` to change the hidden
  text (it defaults to the translated word for \"More\").
  """
  attr :label, :string, default: nil, doc: "The hidden text. Defaults to the translated \"More\"."
  attr :class, :any, default: nil
  attr :rest, :global

  def breadcrumb_ellipsis(assigns) do
    ~H"""
    <span
      data-slot="breadcrumb-ellipsis"
      role="presentation"
      class={cn(["flex size-9 items-center justify-center", @class])}
      {@rest}
    >
      <.icon name="ellipsis" class="size-4" />
      <span class="sr-only">{@label || dgettext("moja_ui", "More")}</span>
    </span>
    """
  end
end
