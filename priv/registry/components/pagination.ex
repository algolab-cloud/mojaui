defmodule MojaUI.Components.Pagination do
  @moduledoc """
  Links to the pages of a list, with previous and next.

  Markup only, no JavaScript. The parts are shadcn/ui new-york v4's, and a page
  link borrows the classes of `button/1` (`outline` when it is the current page,
  `ghost` otherwise):

      <.pagination>
        <.pagination_content>
          <.pagination_item><.pagination_previous patch="?page=1" /></.pagination_item>
          <.pagination_item><.pagination_link patch="?page=1">1</.pagination_link></.pagination_item>
          <.pagination_item>
            <.pagination_link patch="?page=2" current>2</.pagination_link>
          </.pagination_item>
          <.pagination_item><.pagination_ellipsis /></.pagination_item>
          <.pagination_item><.pagination_next patch="?page=3" /></.pagination_item>
        </.pagination_content>
      </.pagination>

  The `<nav>` is named "Pagination" (`label` changes it). The current page has
  `aria-current="page"`. Every link takes `navigate`, `patch` or `href`, as on
  `Phoenix.Component.link/1`: with `patch` the page number can live in the URL
  and the LiveView changes it in `handle_params/3`, with no reload.

  A previous or next link that has nowhere to go is `disabled`: it keeps its
  place, loses its `href`, and carries `role="link"` and `aria-disabled="true"`,
  so it is neither focusable nor followed. The words "Previous" and "Next" are
  hidden on a narrow screen; the link keeps its accessible name there.

  The ellipsis has the hidden text "More pages".

  ## From a number of pages

  `pagination_pages` works out which pages to show, and draws all of it:

      <.pagination>
        <.pagination_pages page={@page} count={@count} path={&("?page=" <> to_string(&1))} />
      </.pagination>

  The row keeps its number of places, so previous and next stay where they are while
  the person goes through the pages. With `on_page` in place of `path` it sends that
  event with `page` (a string), as `data_table` does.

  `variant` picks the look: `numbers`; `segmented`, a tray in which the mark of the current
  page slides to the next one; `compact`, "Page 2 of 9" between the two arrows; or
  `dots`, for a handful of pages where the number says little.

  ## Keyboard

  Pattern: none

  No keys of its own. `Tab` moves between the links and `Enter` follows one. A
  disabled link is skipped.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "pagination"

  @sizes ~w(default xs sm lg icon icon-xs icon-sm icon-lg)

  @doc "The `<nav>` that wraps the pages."
  attr :label, :string,
    default: nil,
    doc: "The accessible name of the `<nav>`. Defaults to the translated word for \"Pagination\"."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def pagination(assigns) do
    ~H"""
    <nav
      aria-label={@label || dgettext("moja_ui", "Pagination")}
      data-slot="pagination"
      class={cn(["mx-auto flex w-full justify-center", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </nav>
    """
  end

  @doc "The `<ul>` of pages."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def pagination_content(assigns) do
    ~H"""
    <ul
      data-slot="pagination-content"
      class={cn(["flex flex-row items-center gap-1", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ul>
    """
  end

  @doc "One `<li>`: a page link, previous, next or the ellipsis."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def pagination_item(assigns) do
    ~H"""
    <li data-slot="pagination-item" class={cn([@class])} {@rest}>
      {render_slot(@inner_block)}
    </li>
    """
  end

  @doc """
  A link to one page. It is an `outline` button when `current` and a `ghost`
  button otherwise, `icon` sized unless `size` says otherwise.
  """
  attr :current, :boolean,
    default: false,
    doc: "The current page: `aria-current=\"page\"` and the `outline` look."

  attr :size, :string,
    default: "icon",
    values: @sizes,
    doc: "A button size. `icon` is a 36 px square."

  attr :disabled, :boolean,
    default: false,
    doc: "No `href`, `aria-disabled=\"true\"` and not focusable."

  attr :navigate, :string, default: nil, doc: "Renders a link that navigates (a new LiveView)."
  attr :patch, :string, default: nil, doc: "Renders a link that patches the current LiveView."
  attr :href, :string, default: nil, doc: "Renders a plain link."
  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(download target rel hreflang referrerpolicy method csrf_token replace),
    doc: "Spread on the link: `aria-label`, `phx-click`, `target`."

  slot :inner_block, required: true

  def pagination_link(assigns) do
    assigns = link_assigns(assigns, assigns.size, assigns.current, nil)

    ~H"""
    <.page_link
      slot_name="pagination-link"
      link_attrs={@link_attrs}
      disabled={@disabled}
      current={@current}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </.page_link>
    """
  end

  @doc """
  The link to the previous page: a Lucide `chevron-left` and the word
  \"Previous\" (hidden on a narrow screen).
  """
  attr :label, :string,
    default: nil,
    doc:
      "The accessible name. Defaults to the translated \"Go to previous page\" " <>
        "(the visible word hides on a narrow screen)."

  attr :disabled, :boolean,
    default: false,
    doc: "No `href`, `aria-disabled=\"true\"` and not focusable."

  attr :navigate, :string, default: nil, doc: "Renders a link that navigates (a new LiveView)."
  attr :patch, :string, default: nil, doc: "Renders a link that patches the current LiveView."
  attr :href, :string, default: nil, doc: "Renders a plain link."
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(download target rel hreflang referrerpolicy replace)

  slot :inner_block,
    doc: "Replaces the visible word. Defaults to the translated \"Previous\"."

  def pagination_previous(assigns) do
    assigns = link_assigns(assigns, "default", false, "gap-1 px-2.5 sm:ps-2.5")

    ~H"""
    <.page_link
      slot_name="pagination-previous"
      link_attrs={@link_attrs}
      disabled={@disabled}
      current={false}
      label={@label || dgettext("moja_ui", "Go to previous page")}
      class={@classes}
      {@rest}
    >
      <.icon name="chevron-left" class="rtl:-scale-x-100" />
      <span class="hidden sm:block">
        {if @inner_block == [], do: dgettext("moja_ui", "Previous"), else: render_slot(@inner_block)}
      </span>
    </.page_link>
    """
  end

  @doc """
  The link to the next page: the word \"Next\" (hidden on a narrow screen) and a
  Lucide `chevron-right`.
  """
  attr :label, :string,
    default: nil,
    doc:
      "The accessible name. Defaults to the translated \"Go to next page\" " <>
        "(the visible word hides on a narrow screen)."

  attr :disabled, :boolean,
    default: false,
    doc: "No `href`, `aria-disabled=\"true\"` and not focusable."

  attr :navigate, :string, default: nil, doc: "Renders a link that navigates (a new LiveView)."
  attr :patch, :string, default: nil, doc: "Renders a link that patches the current LiveView."
  attr :href, :string, default: nil, doc: "Renders a plain link."
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(download target rel hreflang referrerpolicy replace)

  slot :inner_block,
    doc: "Replaces the visible word. Defaults to the translated \"Next\"."

  def pagination_next(assigns) do
    assigns = link_assigns(assigns, "default", false, "gap-1 px-2.5 sm:pe-2.5")

    ~H"""
    <.page_link
      slot_name="pagination-next"
      link_attrs={@link_attrs}
      disabled={@disabled}
      current={false}
      label={@label || dgettext("moja_ui", "Go to next page")}
      class={@classes}
      {@rest}
    >
      <span class="hidden sm:block">
        {if @inner_block == [], do: dgettext("moja_ui", "Next"), else: render_slot(@inner_block)}
      </span>
      <.icon name="chevron-right" class="rtl:-scale-x-100" />
    </.page_link>
    """
  end

  @doc """
  Stands for the pages that are not shown. Pass `label` to change the hidden
  text (it defaults to the translated \"More pages\").
  """
  attr :label, :string,
    default: nil,
    doc: "The hidden text. Defaults to the translated \"More pages\"."

  attr :class, :any, default: nil
  attr :rest, :global

  def pagination_ellipsis(assigns) do
    ~H"""
    <span
      data-slot="pagination-ellipsis"
      class={cn(["flex size-9 items-center justify-center", @class])}
      {@rest}
    >
      <.icon name="ellipsis" class="size-4" />
      <span class="sr-only">{@label || dgettext("moja_ui", "More pages")}</span>
    </span>
    """
  end

  @doc """
  The whole list: previous, the pages with an ellipsis where some are left out,
  and next.
  """
  attr :page, :integer, required: true, doc: "The current page, from 1."
  attr :count, :integer, required: true, doc: "How many pages there are."

  attr :path, :any,
    default: nil,
    doc: "A function from a page to a path, which the links patch to."

  attr :on_page, :any,
    default: nil,
    doc: "Event name or `%JS{}`, in place of `path`. Sends `page`."

  attr :target, :any, default: nil, doc: "`phx-target` for `on_page`."

  attr :variant, :string,
    default: "numbers",
    values: ~w(numbers segmented compact dots),
    doc: "The look. `dots` is for a handful of pages."

  attr :siblings, :integer,
    default: 1,
    doc: "How many pages to show on each side of the current one."

  attr :size, :string, default: "default", values: ~w(default sm), doc: "36 or 32 px."
  attr :class, :any, default: nil, doc: "Merged on the list."
  attr :rest, :global

  def pagination_pages(assigns) do
    %{path: path, on_page: on_page, variant: variant} = assigns

    if path == nil == (on_page == nil) do
      raise ArgumentError, "<.pagination_pages> needs either `path` or `on_page`."
    end

    if variant not in ~w(numbers segmented compact dots) do
      raise ArgumentError,
            "<.pagination_pages> has no variant #{inspect(variant)}; " <>
              "use numbers, segmented, compact or dots"
    end

    count = max(assigns.count, 1)
    page = assigns.page |> max(1) |> min(count)

    places =
      case variant do
        "compact" -> []
        "dots" -> Enum.to_list(1..count)
        _ -> places(page, count, max(assigns.siblings, 0))
      end

    assigns =
      assigns
      |> assign(page: page, count: count, places: places)
      |> assign(:icon_size, if(assigns.size == "sm", do: "icon-sm", else: "icon"))

    ~H"""
    <.pagination_content
      data-variant={@variant}
      data-slide={@variant == "segmented" && "box"}
      class={
        cn([
          @variant == "segmented" && "gap-0.5 rounded-lg bg-muted p-1",
          @variant == "dots" && "gap-0",
          @class
        ])
      }
      {@rest}
    >
      <.pagination_item>
        <.step
          to={@page - 1}
          disabled={@page <= 1}
          label={dgettext("moja_ui", "Go to previous page")}
          size={@icon_size}
          path={@path}
          on_page={@on_page}
          target={@target}
        >
          <.icon name="chevron-left" class="rtl:-scale-x-100" />
        </.step>
      </.pagination_item>
      <.pagination_item :if={@variant == "compact"} class="px-2 text-sm tabular-nums">
        <span aria-current="page">
          {dgettext("moja_ui", "Page %{page} of %{count}", page: @page, count: @count)}
        </span>
      </.pagination_item>
      <.pagination_item :for={place <- @places}>
        <.pagination_ellipsis :if={place == :gap} class={@size == "sm" && "size-8"} />
        <.step
          :if={place != :gap and @variant != "dots"}
          to={place}
          current={place == @page}
          size={@icon_size}
          path={@path}
          on_page={@on_page}
          target={@target}
          class="tabular-nums"
        >
          {place}
        </.step>
        <.step
          :if={place != :gap and @variant == "dots"}
          to={place}
          current={place == @page}
          label={dgettext("moja_ui", "Page %{n}", n: place)}
          dot
          path={@path}
          on_page={@on_page}
          target={@target}
        >
          <span class={[
            "block h-2 rounded-full transition-[width,background-color] duration-(--motion-base) ease-enter",
            if(place == @page, do: "w-5 bg-primary", else: "w-2 bg-muted-foreground/40")
          ]}></span>
        </.step>
      </.pagination_item>
      <.pagination_item>
        <.step
          to={@page + 1}
          disabled={@page >= @count}
          label={dgettext("moja_ui", "Go to next page")}
          size={@icon_size}
          path={@path}
          on_page={@on_page}
          target={@target}
        >
          <.icon name="chevron-right" class="rtl:-scale-x-100" />
        </.step>
      </.pagination_item>
    </.pagination_content>
    """
  end

  # The first page, the last one and those around the current one. A gap always
  # stands for two pages or more, and the number of places never changes.
  defp places(page, count, siblings) do
    room = 2 * siblings + 5

    cond do
      count <= room ->
        Enum.to_list(1..count)

      page <= siblings + 3 ->
        Enum.to_list(1..(room - 2)) ++ [:gap, count]

      page >= count - siblings - 2 ->
        [1, :gap] ++ Enum.to_list((count - room + 3)..count)

      true ->
        [1, :gap] ++ Enum.to_list((page - siblings)..(page + siblings)) ++ [:gap, count]
    end
  end

  attr :to, :integer, required: true
  attr :current, :boolean, default: false
  attr :disabled, :boolean, default: false
  attr :label, :string, default: nil
  attr :size, :string, default: "icon"
  attr :dot, :boolean, default: false
  attr :path, :any, required: true
  attr :on_page, :any, required: true
  attr :target, :any, required: true
  attr :class, :any, default: nil
  slot :inner_block, required: true

  # One place in `pagination_pages`: a link with `path`, a button with `on_page`.
  defp step(assigns) do
    variant = if assigns.current, do: "outline", else: "ghost"

    assigns =
      assign(
        assigns,
        :classes,
        if(assigns.dot,
          do: "flex h-6 min-w-6 items-center justify-center rounded-sm",
          else: cn([button_variants(variant: variant, size: assigns.size), assigns.class])
        )
      )

    ~H"""
    <.page_link
      :if={@path}
      slot_name="pagination-link"
      link_attrs={if @disabled, do: [], else: [patch: @path.(@to)]}
      disabled={@disabled}
      current={@current}
      label={@label}
      class={@classes}
    >
      {render_slot(@inner_block)}
    </.page_link>
    <button
      :if={!@path}
      type="button"
      disabled={@disabled}
      aria-current={@current && "page"}
      aria-label={@label}
      data-slot="pagination-link"
      phx-click={@on_page}
      phx-target={@target}
      phx-value-page={@to}
      class={@classes}
    >
      {render_slot(@inner_block)}
    </button>
    """
  end

  # The classes and the link attributes shared by the three link parts. The
  # classes are the button's: `outline` for the current page, `ghost` otherwise.
  defp link_assigns(assigns, size, active?, extra) do
    link_attrs =
      for {key, value} <- [navigate: assigns.navigate, patch: assigns.patch, href: assigns.href],
          value != nil,
          do: {key, value}

    assigns
    |> assign(:link_attrs, link_attrs)
    |> assign(
      :classes,
      cn([
        button_variants(variant: if(active?, do: "outline", else: "ghost"), size: size),
        extra,
        assigns.class
      ])
    )
  end

  attr :slot_name, :string, required: true
  attr :link_attrs, :list, required: true
  attr :disabled, :boolean, required: true
  attr :current, :boolean, required: true
  attr :label, :string, default: nil
  attr :class, :string, required: true
  attr :rest, :global
  slot :inner_block, required: true

  # The name is one attribute: an empty `aria-label` written before the
  # caller's own would be the one the browser reads.
  defp page_link(%{label: nil, rest: %{"aria-label": label} = rest} = assigns) do
    page_link(%{assigns | label: label, rest: Map.delete(rest, :"aria-label")})
  end

  # A disabled link has no `href`, so the browser does not follow it or focus it;
  # `role="link"` and `aria-disabled` say what it is to assistive technology.
  defp page_link(%{disabled: true} = assigns) do
    ~H"""
    <a
      role="link"
      aria-disabled="true"
      aria-label={@label}
      data-slot={@slot_name}
      class={@class}
      {@rest}
    >
      {render_slot(@inner_block)}
    </a>
    """
  end

  defp page_link(assigns) do
    ~H"""
    <.link
      {@link_attrs}
      aria-current={@current && "page"}
      aria-label={@label}
      data-slot={@slot_name}
      data-active={@current && "true"}
      class={@class}
      {@rest}
    >
      {render_slot(@inner_block)}
    </.link>
    """
  end
end
