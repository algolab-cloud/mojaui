defmodule MojaUI.Components.Pagination do
  @moduledoc """
  Links to the pages of a list, with previous and next.

  Class A: markup only, no JavaScript. The parts are shadcn/ui new-york v4's, and
  a page link borrows the classes of `button/1` (`outline` when it is the current
  page, `ghost` otherwise):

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

  The ellipsis has the hidden text "More pages". Working out which pages to show
  is the caller's job: this component only draws what it is given.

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
