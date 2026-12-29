defmodule MojaUI.Components.Segmented do
  @moduledoc """
  A row of choices on a muted track, a group of range buttons, and a live dot.

  Markup only, no JavaScript. `items` are maps with a `:value`, a `:label`
  (already translated by the caller) and, for `segmented_tabs/1`, a `:patch`
  path.

  `segmented_tabs/1` with `:patch` on every item is a `<nav>` of links; the chosen
  one has `aria-current="page"`. Without `:patch` it is a group of buttons that send
  `on_change` with `value`, and the chosen one has `aria-pressed="true"`.
  `label` names the nav or the group and is required. A button that sends more than its
  value takes its own attributes as `:rest`, such as `%{"phx-value-view": "week"}`.

      <.segmented_tabs label="Calls" value="all"
        items={[%{value: "all", label: "All", patch: "?v=all"},
                %{value: "missed", label: "Missed", patch: "?v=missed"}]} />

      <.range_buttons label="Range" value="14" on_change="set_range"
        items={[%{value: "7", label: "7D"}, %{value: "14", label: "14D"}]} />

      <.live_dot>Live</.live_dot>

  `live_dot/1` is a small dot with a soft pulse that stops for reduced motion. With
  no text of its own it says "Live" to a screen reader.

  ## Keyboard

  Pattern: none

  No keys of its own. `Tab` moves between the links or buttons; `Enter` and `Space`
  choose one.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "segmented"

  @track "inline-flex h-9 w-fit max-w-full items-center gap-0.5 overflow-x-auto rounded-lg bg-muted p-[3px] text-muted-foreground"

  @segment "inline-flex h-[calc(100%-1px)] items-center justify-center rounded-md border border-transparent px-3 text-sm font-medium whitespace-nowrap transition-colors duration-(--motion-base) ease-enter hover:text-foreground"

  @segment_on "bg-background text-foreground shadow-sm dark:border-input dark:bg-input/30"

  @doc "Choices on a muted track."
  attr :items, :list,
    required: true,
    doc: "Maps with `:value`, `:label` and, for links, `:patch`."

  attr :value, :any, default: nil, doc: "The chosen item's value."

  attr :label, :string,
    default: nil,
    doc: "The accessible name of the nav or the group. Required."

  attr :on_change, :any, default: nil, doc: "Event name or `%JS{}` for the button form."
  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :class, :any, default: nil
  attr :rest, :global

  def segmented_tabs(assigns) do
    require_label!(assigns, "segmented_tabs")
    links? = assigns.items != [] and Enum.all?(assigns.items, &Map.has_key?(&1, :patch))
    assigns = assign(assigns, links?: links?, track: @track, segment: @segment, on: @segment_on)

    ~H"""
    <nav
      :if={@links?}
      aria-label={@label}
      data-slot="segmented-tabs"
      data-slide="default"
      class={cn([@track, @class])}
      {@rest}
    >
      <.link
        :for={item <- @items}
        patch={item.patch}
        aria-current={chosen?(item, @value) && "page"}
        data-value={item.value}
        class={cn([@segment, chosen?(item, @value) && @on])}
      >
        {item.label}
      </.link>
    </nav>
    <div
      :if={!@links?}
      role="group"
      aria-label={@label}
      data-slot="segmented-tabs"
      data-slide="default"
      class={cn([@track, @class])}
      {@rest}
    >
      <button
        :for={item <- @items}
        type="button"
        aria-pressed={to_string(chosen?(item, @value))}
        data-value={item.value}
        phx-click={@on_change}
        value={item.value}
        phx-target={@target}
        class={cn([@segment, chosen?(item, @value) && @on])}
        {item[:rest] || %{}}
      >
        {item.label}
      </button>
    </div>
    """
  end

  @doc "A group of small buttons, one of which is pressed."
  attr :items, :list, required: true, doc: "Maps with `:value` and `:label`."
  attr :value, :any, default: nil
  attr :label, :string, default: nil, doc: "The accessible name of the group. Required."
  attr :on_change, :any, default: nil, doc: "Event name or `%JS{}`, sent with `value`."
  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :class, :any, default: nil
  attr :rest, :global

  def range_buttons(assigns) do
    require_label!(assigns, "range_buttons")

    ~H"""
    <div
      role="group"
      aria-label={@label}
      data-slot="range-buttons"
      class={cn(["inline-flex gap-1", @class])}
      {@rest}
    >
      <button
        :for={item <- @items}
        type="button"
        aria-pressed={to_string(chosen?(item, @value))}
        data-value={item.value}
        phx-click={@on_change}
        value={item.value}
        phx-target={@target}
        class={
          cn([
            "inline-flex h-8 items-center justify-center rounded-md px-2.5 text-sm font-medium whitespace-nowrap transition-[color,background-color,scale] duration-(--motion-fast) ease-enter active:scale-(--press)",
            (chosen?(item, @value) && "bg-primary text-primary-foreground") ||
              "border border-input bg-background hover:bg-accent hover:text-accent-foreground"
          ])
        }
      >
        {item.label}
      </button>
    </div>
    """
  end

  @doc "A small dot with a soft pulse, and optional text."
  attr :label, :string,
    default: nil,
    doc: ~s(Spoken when there is no text. Defaults to the translated "Live".)

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, doc: "Text next to the dot."

  def live_dot(assigns) do
    ~H"""
    <span data-slot="live-dot" class={cn(["inline-flex items-center gap-1.5", @class])} {@rest}>
      <i aria-hidden="true" class="size-2 shrink-0 rounded-full bg-primary motion-safe:animate-pulse"></i>
      <span :if={@inner_block == []} class="sr-only">{@label || dgettext("moja_ui", "Live")}</span>
      {render_slot(@inner_block)}
    </span>
    """
  end

  defp chosen?(item, value), do: not is_nil(value) and to_string(item.value) == to_string(value)

  defp require_label!(%{label: label}, name) when label in [nil, ""],
    do: raise(ArgumentError, "#{name} needs a `label`, the accessible name of the group")

  defp require_label!(_assigns, _name), do: :ok
end
