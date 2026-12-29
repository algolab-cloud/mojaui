defmodule MojaUI.Components.Breadcrumb do
  @moduledoc """
  The path to the current page, as a list of links.

  Markup only, no JavaScript. Put the parts together as in shadcn/ui new-york
  v4:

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

  `variant` on a separator picks another mark: `slash`, `dot` or `arrow`.

  ## From a list

  `breadcrumb_trail` draws the whole path from a list, and folds the middle of a
  long one. A press on the ellipsis opens the levels that were left out and puts the
  focus on the first of them; no trip to the server:

      <.breadcrumb_trail
        id="path"
        max={4}
        items={[
          %{label: "Home", navigate: "/"},
          %{label: "Reports", navigate: "/reports"},
          %{label: "Sales"}
        ]}
      />

  `breadcrumb_ellipsis` stands for the levels you left out. It draws a Lucide
  `ellipsis` and a hidden "More". Put it inside a `dropdown_menu` trigger to let
  people reach those levels.

  ## Keyboard

  Pattern: Breadcrumb

  | Key | Action |
  |---|---|
  | `Tab` | Moves to the next link in the path. The current page is not focusable |
  | `Enter` | Follows the focused link. On the ellipsis of a `breadcrumb_trail`, opens the hidden levels |
  | `Space` | On the ellipsis of a `breadcrumb_trail`, opens the hidden levels |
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
  attr :variant, :string,
    default: "chevron",
    values: ~w(chevron slash dot arrow),
    doc: "The mark, when there is no content."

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
        <.mark variant={@variant} />
      <% else %>
        {render_slot(@inner_block)}
      <% end %>
    </li>
    """
  end

  # An icon of the size the list item sets; the ones with a direction turn with the page.
  defp mark(%{variant: "chevron"} = assigns) do
    ~H"""
    <.icon name="chevron-right" class="rtl:-scale-x-100" />
    """
  end

  defp mark(%{variant: variant} = assigns) when variant in ~w(slash dot arrow) do
    assigns = assign(assigns, :name, if(variant == "arrow", do: "arrow-right", else: variant))

    ~H"""
    <.icon name={@name} class="rtl:-scale-x-100" />
    """
  end

  defp mark(%{variant: other}) do
    raise ArgumentError,
          "<.breadcrumb_separator> has no variant #{inspect(other)}; " <>
            "use chevron, slash, dot or arrow"
  end

  @doc """
  The whole path from a list. The last item is the current page. With more than
  `max` items the middle folds into an ellipsis that opens it.
  """
  attr :id, :string, required: true, doc: "The ellipsis and the hidden levels are found by it."

  attr :items, :list,
    required: true,
    doc: "Maps with `label` and `navigate`, `patch` or `href`. The last one is the current page."

  attr :max, :integer,
    default: 4,
    doc: "How many levels to show at most, the first one counted. At least 2."

  attr :separator, :string,
    default: "chevron",
    values: ~w(chevron slash dot arrow),
    doc: "The mark between two levels."

  attr :label, :string,
    default: nil,
    doc: "The accessible name of the `<nav>`. Defaults to the translated word for \"Breadcrumb\"."

  attr :expand_label, :string,
    default: nil,
    doc: "The name of the ellipsis. Defaults to the translated \"Show the full path\"."

  attr :class, :any, default: nil
  attr :rest, :global

  def breadcrumb_trail(assigns) do
    if assigns.max < 2 do
      raise ArgumentError, "<.breadcrumb_trail max={#{assigns.max}}> must be at least 2."
    end

    last = length(assigns.items) - 1
    # The first level, then as many of the last ones as `max` leaves room for.
    folded = if last + 1 > assigns.max, do: 1..(last - assigns.max + 1)//1, else: 1..0//1

    levels =
      for {item, index} <- Enum.with_index(assigns.items) do
        %{
          label: item.label,
          link: Map.take(item, [:navigate, :patch, :href]),
          index: index,
          current: index == last,
          folded: index in folded
        }
      end

    assigns = assign(assigns, levels: levels, folded: folded)

    ~H"""
    <.breadcrumb id={@id} label={@label} class={@class} {@rest}>
      <.breadcrumb_list>
        <%= for level <- @levels do %>
          <.breadcrumb_separator
            :if={level.index > 0}
            variant={@separator}
            data-folded={level.folded}
            hidden={level.folded}
            class={level.folded && "animate-enter"}
          />
          <.breadcrumb_item
            data-folded={level.folded}
            hidden={level.folded}
            class={level.folded && "animate-enter"}
          >
            <.breadcrumb_page :if={level.current}>{level.label}</.breadcrumb_page>
            <.breadcrumb_link :if={!level.current} id={"#{@id}-#{level.index}"} {level.link}>
              {level.label}
            </.breadcrumb_link>
          </.breadcrumb_item>
          <%= if level.index == 0 and Enum.any?(@folded) do %>
            <.breadcrumb_separator variant={@separator} data-fold />
            <.breadcrumb_item data-fold>
              <button
                id={"#{@id}-expand"}
                type="button"
                class="flex size-6 cursor-pointer items-center justify-center rounded-sm transition-colors hover:bg-accent hover:text-accent-foreground"
                phx-click={unfold(@id)}
              >
                <.icon name="ellipsis" class="size-4" />
                <span class="sr-only">
                  {@expand_label || dgettext("moja_ui", "Show the full path")}
                </span>
              </button>
            </.breadcrumb_item>
          <% end %>
        <% end %>
      </.breadcrumb_list>
    </.breadcrumb>
    """
  end

  # The first hidden level takes the focus, because the button that had it goes. An
  # attribute changes at once, where a class and `JS.hide` wait for the next frame: so the
  # level can take the focus before the button is hidden, and it is never lost.
  defp unfold(id) do
    JS.remove_attribute("hidden", to: "##{id} [data-folded]")
    |> JS.focus(to: "##{id}-1")
    |> JS.set_attribute({"hidden", "hidden"}, to: "##{id} [data-fold]")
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
