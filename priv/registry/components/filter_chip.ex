defmodule MojaUI.Components.FilterChip do
  @moduledoc """
  A button that shows one filter and its current value, and the filters in force.

  Class A: markup only, no JavaScript. `filter_chip/1` is a control, so it is a
  `rounded-md` button like the others and not a pill. It has a label, the current
  value when there is one and a chevron; `active` gives it the selected look.
  It does not open anything itself: wire it with `phx-click`, or put it in a
  `dropdown_menu_trigger`, and pass `aria-expanded` and `aria-haspopup` in `rest`.

      <.filter_chip label="Status" value="Successful" active phx-click="open_status" />

  `active_filters/1` lists the filters in force as removable chips, with the number
  of results and a clear link. `filters` is `[{label, value, path}]`; each chip
  patches to `path`, the URL without that filter. It renders nothing when no filter
  is set and no `count` is given.

      <.active_filters id="calls-filters" count={42} filters={[{"Status", "Missed", "?"}]}
        clear_path="?" />

  ## Keyboard

  Pattern: none

  No keys of its own. `Tab` moves between the chips, `Enter` and `Space` press one.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "filter_chip"

  @doc "One filter as a button."
  attr :label, :string, required: true, doc: "The filter's name."
  attr :value, :string, default: nil, doc: "The chosen value, shown after the label."
  attr :active, :boolean, default: false, doc: "A filter is set: the selected look."
  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(disabled name value form),
    doc: "Spread on the button: `phx-click`, `aria-expanded`, `aria-haspopup`."

  def filter_chip(assigns) do
    ~H"""
    <button
      type="button"
      data-slot="filter-chip"
      data-active={to_string(@active)}
      class={
        cn([
          "inline-flex h-8 items-center gap-1.5 rounded-md border px-3 text-sm font-medium",
          "transition-colors disabled:pointer-events-none disabled:opacity-50",
          (@active && "border-foreground/20 bg-accent text-foreground") ||
            "border-input bg-background text-muted-foreground hover:bg-accent hover:text-foreground",
          @class
        ])
      }
      {@rest}
    >
      {@label}
      <span :if={@value} class="text-muted-foreground">{@value}</span>
      <.icon name="chevron-down" class="size-3.5 opacity-50" />
    </button>
    """
  end

  @doc "The filters in force as removable chips, with a result count and a clear link."
  attr :id, :string, required: true

  attr :filters, :list,
    default: [],
    doc: "`{label, value, path}` for each filter. Each chip patches to `path`."

  attr :clear_path, :string, default: nil, doc: "Where the Clear filters link patches to."
  attr :count, :integer, default: nil, doc: "The number of results."

  attr :noun, :string,
    default: nil,
    doc: ~s(What is counted. Defaults to the translated "results".)

  attr :class, :any, default: nil
  attr :rest, :global

  def active_filters(assigns) do
    ~H"""
    <div
      :if={@filters != [] or @count}
      id={@id}
      data-slot="active-filters"
      class={cn(["flex flex-wrap items-center gap-2 text-xs", @class])}
      {@rest}
    >
      <span :if={@count} class="me-1 text-muted-foreground tabular-nums">
        {@count} {@noun || dgettext("moja_ui", "results")}
      </span>
      <.link
        :for={{label, value, path} <- @filters}
        patch={path}
        data-filter={label}
        aria-label={
          dgettext("moja_ui", "Remove filter %{label}: %{value}", label: label, value: value)
        }
        class="inline-flex items-center gap-1 rounded-md border border-input bg-background py-0.5 ps-2.5 pe-1.5 text-foreground transition-colors hover:bg-accent"
      >
        <span class="text-muted-foreground">{label}</span> {value}
        <.icon name="x" class="size-3 text-muted-foreground" />
      </.link>
      <.link
        :if={@filters != [] and @clear_path}
        id={"#{@id}-clear"}
        patch={@clear_path}
        class="rounded-sm px-1 font-medium text-muted-foreground hover:text-foreground"
      >
        {dgettext("moja_ui", "Clear filters")}
      </.link>
    </div>
    """
  end
end
