defmodule MojaUI.Components.DataList do
  @moduledoc """
  A stacked list of records for a narrow screen, where a table does not fit.

  Class A: markup only, no JavaScript. It does not hide itself: pair it with a
  `table` and give the list `class="md:hidden"` and the table `max-md:hidden`.

  Each item has a title with a value at the end, an optional line under them,
  `:meta` label and value pairs in two columns, a footer with a start and an end
  side, and an optional full-width `:body`. An item with `navigate`, `patch` or
  `href` has a link on its title that covers the whole item.

      <.data_list class="md:hidden">
        <.data_list_item title="INV-1042" value="TZS 120,000" sub="2 Dec" patch="?id=1042">
          <:meta label="Customer">Asha</:meta>
          <:footer_start><.badge>Paid</.badge></:footer_start>
          <:footer_end>10:42</:footer_end>
        </.data_list_item>
      </.data_list>

  `framed` (default `true`) draws a border and `rounded-xl` corners. With
  `framed={false}` the items only have a rule between them, for an open layout.
  For an empty list, show an `empty`.

  ## Keyboard

  Pattern: none

  No keys of its own. `Tab` moves between the item links.
  """
  use MojaUI.Component

  @moja_ui_name "data_list"

  @doc "The list."
  attr :framed, :boolean, default: true, doc: "Draws a border and `rounded-xl`. `false` is open."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "`data_list_item`s."

  def data_list(assigns) do
    ~H"""
    <ul
      data-slot="data-list"
      class={cn(["divide-y", @framed && "overflow-hidden rounded-xl border", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ul>
    """
  end

  @doc "One record."
  attr :title, :string, required: true
  attr :value, :string, default: nil, doc: "Shown at the end of the title line."
  attr :sub, :string, default: nil, doc: "A small line under the title."
  attr :current, :boolean, default: false, doc: "The selected record. Sets `aria-current`."
  attr :navigate, :string, default: nil, doc: "The title links to a new LiveView."
  attr :patch, :string, default: nil, doc: "The title patches the current LiveView."
  attr :href, :string, default: nil, doc: "The title is a plain link."
  attr :class, :any, default: nil
  attr :rest, :global

  slot :meta, doc: "A label and a value, two to a row." do
    attr :label, :string, required: true
  end

  slot :footer_start
  slot :footer_end
  slot :body, doc: "Full-width content under the footer, such as an inline form."

  def data_list_item(assigns) do
    assigns =
      assign(assigns,
        link?: assigns.navigate || assigns.patch || assigns.href,
        footer?: assigns.footer_start != [] or assigns.footer_end != []
      )

    ~H"""
    <li
      data-slot="data-list-item"
      aria-current={@current && "true"}
      class={
        cn([
          "relative px-4 py-3 transition-colors",
          @current && "border-s-2 border-s-foreground bg-muted/30 ps-3.5",
          @link? && "hover:bg-muted/30",
          @class
        ])
      }
      {@rest}
    >
      <div class="flex items-start justify-between gap-3">
        <.link
          :if={@link?}
          navigate={@navigate}
          patch={@patch}
          href={@href}
          class="min-w-0 truncate text-sm font-medium after:absolute after:inset-0"
        >
          {@title}
        </.link>
        <span :if={!@link?} class="min-w-0 truncate text-sm font-medium">{@title}</span>
        <span :if={@value} class="shrink-0 text-sm font-medium tabular-nums">{@value}</span>
      </div>
      <p :if={@sub} class="mt-0.5 text-xs text-muted-foreground">{@sub}</p>
      <dl
        :if={@meta != []}
        data-slot="data-list-item-meta"
        class="mt-2 grid grid-cols-2 gap-x-4 gap-y-1"
      >
        <div :for={m <- @meta} class="flex min-w-0 items-center gap-1.5">
          <dt class="shrink-0 text-xs text-muted-foreground">{m.label}</dt>
          <dd class="truncate text-xs">{render_slot(m)}</dd>
        </div>
      </dl>
      <div
        :if={@footer?}
        data-slot="data-list-item-footer"
        class="mt-2 flex items-center justify-between gap-3"
      >
        <div class="text-xs">{render_slot(@footer_start)}</div>
        <div class="text-xs text-muted-foreground">{render_slot(@footer_end)}</div>
      </div>
      <div :if={@body != []} data-slot="data-list-item-body" class="relative mt-3">
        {render_slot(@body)}
      </div>
    </li>
    """
  end
end
