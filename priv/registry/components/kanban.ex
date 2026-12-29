defmodule MojaUI.Components.Kanban do
  @moduledoc """
  A board of columns whose cards a person moves within a column and to another one.

      <.kanban id="board" label="Orders" columns={@columns} on_change="move">
        <:card :let={card}>{card.label}</:card>
      </.kanban>

  It moves things with the same script as `sortable`, so a mouse, a finger and the keys all
  work, and a patch from the server in the middle of a move does not end it.

  ## Columns and cards

  `columns` is a list of maps (atom or string keys):

    * `value` (unique) and `label`;
    * `cards`: a list of maps with `value` (unique on the board) and `label`, the name that
      is announced. Anything else in them is yours, for the `:card` slot. A card with
      `disabled` stays where it is;
    * `limit`: how many cards the column should hold;
    * `collapsed`: folded to a narrow strip, which still takes cards;
    * `tone`: a dot before the name, a chart or a status colour of the theme;
    * `disabled`: the column itself cannot be moved.

  ## The event

  Letting go sends `on_change` once, with `item` (the card), `from` and `to` (columns),
  `index` (the place in the new column, from 0) and `value` (the cards of the new column in
  order). `move/2` puts the card there:

      def handle_event("move", params, socket),
        do: {:noreply, update(socket, :columns, &MojaUI.Components.Kanban.move(&1, params))}

  The card waits at its new place for the answer. If the server does not move it, it slides
  back, so a change is refused by doing nothing. Say why in a toast or beside the board.

  ## A limit

  A column with `limit` shows "3/4". A full one takes no card from another column, and says
  so. With `when_full="allow"` it does, and the count turns red. The browser only
  helps here: check the limit in your event handler too.

  ## Columns in another order, and folded

  With `on_column_change` every column has a grip in its head, and the event is as in
  `sortable`: `MojaUI.Components.Sortable.reorder(columns, params, :value)`. With
  `on_open_change` each has a button that folds it; the event has `value` (the column) and
  `open`, and you set `collapsed`.

  ## Size

  `column_width` is `sm`, `default`, `lg` or `fill`, which shares the room among them. `size="sm"` puts
  the cards closer together. With `list_class="max-h-96"` the cards of a long column scroll in
  it. On a phone a column is almost as wide as the screen, and the next one looks round the corner.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Tab` | Moves to the grip of the next card, which shows while it has the focus |
  | `Space`, `Enter` | Picks the card or the column up; again, puts it down |
  | `ArrowUp`, `ArrowDown` | Moves the held card within its column |
  | `ArrowLeft`, `ArrowRight` | Moves the held card to the next column that has room, or the held column by one |
  | `Home`, `End` | Moves it to the first or the last place |
  | `Escape` | Puts it back where it was, also while dragging |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Icon, only: [icon: 1]

  import MojaUI.Components.Sortable,
    only: [move_area: 1, sortable_handle: 1, list_attrs: 2, item_attrs: 3, item_id: 2]

  @moja_ui_name "kanban"

  @widths %{
    "sm" => "w-60 shrink-0",
    "default" => "w-72 shrink-0",
    "lg" => "w-88 shrink-0",
    "fill" => "min-w-52 flex-1"
  }

  @tones %{
    "chart-1" => "bg-chart-1",
    "chart-2" => "bg-chart-2",
    "chart-3" => "bg-chart-3",
    "chart-4" => "bg-chart-4",
    "chart-5" => "bg-chart-5",
    "primary" => "bg-primary",
    "muted" => "bg-muted-foreground",
    "success" => "bg-success",
    "warning" => "bg-warning",
    "info" => "bg-info",
    "destructive" => "bg-destructive"
  }

  attr :id, :string, required: true
  attr :label, :string, required: true, doc: "The board's name for a screen reader."
  attr :columns, :list, required: true, doc: "The columns with their cards, see above."

  attr :on_change, :any,
    default: nil,
    doc: "Event name or `%JS{}`; receives `item`, `from`, `to`, `index` and `value`."

  attr :on_column_change, :any,
    default: nil,
    doc: "Lets a person move the columns; receives `item`, `index` and `value`."

  attr :on_open_change, :any,
    default: nil,
    doc: "Lets a person fold a column; receives `value` and `open`."

  attr :target, :any, default: nil, doc: "`phx-target` for the events."

  attr :handle, :string,
    default: "item",
    values: ~w(item start end),
    doc: "The whole card is the grip, or a grip at its start or end."

  attr :indicator, :string,
    default: "placeholder",
    values: ~w(placeholder gap line),
    doc: "What shows the new place: a faded copy, an empty box or a line."

  attr :variant, :string,
    default: "muted",
    values: ~w(muted outline plain),
    doc: "The column: a tray, a box with a border, or nothing."

  attr :size, :string, default: "default", values: ~w(default sm), doc: "`sm` has less space."

  attr :column_width, :string,
    default: "default",
    values: ~w(sm default lg fill),
    doc: "How wide a column is. `fill` shares the room."

  attr :when_full, :string,
    default: "refuse",
    values: ~w(refuse allow),
    doc: "Whether a column at its `limit` takes a card from another one."

  attr :disabled, :boolean, default: false, doc: "Nothing can be moved."
  attr :class, :any, default: nil, doc: "On the wrapper."
  attr :column_class, :any, default: nil, doc: "On every column."
  attr :list_class, :any, default: nil, doc: "On the cards of a column, such as `max-h-96`."
  attr :card_class, :any, default: nil, doc: "On every card."
  attr :rest, :global

  slot :card, required: true, doc: "What a card shows; `:let` is the card."

  slot :column_action,
    doc: "At the end of a column's head, such as a button; `:let` is the column."

  slot :column_footer, doc: "Under the cards of a column; `:let` is the column."
  slot :empty, doc: "In a column without cards; `:let` is the column."

  def kanban(assigns) do
    assigns =
      assign(assigns,
        lanes: Enum.map(assigns.columns, &lane(&1, assigns)),
        width: Map.fetch!(@widths, assigns.column_width),
        grab: if(assigns.handle == "item", do: "item"),
        columns_attrs:
          list_attrs("",
            kind: "column",
            label: assigns.label,
            axis: "row",
            on_move: assigns.on_column_change,
            target: assigns.target
          )
      )

    ~H"""
    <.move_area
      id={@id}
      indicator={@indicator}
      data-slot="kanban"
      class={["group/kanban min-w-0", @class]}
      {@rest}
    >
      <ul
        id={"#{@id}-columns"}
        role="list"
        aria-label={@label}
        data-slot="kanban-columns"
        class={[
          "relative -m-1 flex items-stretch overflow-x-auto overflow-y-hidden p-1",
          "max-sm:snap-x max-sm:snap-mandatory max-sm:group-data-moving/kanban:snap-none",
          if(@size == "sm", do: "gap-2", else: "gap-3")
        ]}
        {@columns_attrs}
      >
        <li
          :for={lane <- @lanes}
          id={lane.id}
          data-slot="kanban-column"
          data-collapsed={lane.collapsed}
          class={
            cn([
              "relative flex flex-col rounded-lg text-sm max-sm:snap-center",
              @variant == "muted" && "bg-muted/60",
              @variant == "outline" && "border bg-background",
              if(lane.collapsed,
                do: "w-11 shrink-0",
                else: [@width, "max-sm:w-[85%] max-sm:flex-none"]
              ),
              @column_class
            ])
          }
          {item_attrs(lane.value, lane.label, disabled: @disabled || lane.disabled)}
        >
          <div
            data-slot="kanban-column-header"
            class={[
              "flex items-center gap-2",
              if(lane.collapsed, do: "grow flex-col px-1 py-2", else: "min-h-11 ps-3 pe-2"),
              @variant == "plain" && !lane.collapsed && "ps-1 pe-0"
            ]}
          >
            <button
              :if={@on_open_change}
              type="button"
              id={"#{lane.id}-toggle"}
              aria-expanded={to_string(!lane.collapsed)}
              aria-label={fold_label(lane)}
              phx-click={toggle(@on_open_change, @target, lane)}
              class="-ms-1 inline-flex size-6 shrink-0 items-center justify-center rounded-sm text-muted-foreground hover:text-foreground pointer-coarse:size-9"
            >
              <.icon
                name={if lane.collapsed, do: "chevrons-right", else: "chevrons-left"}
                class="rtl:-scale-x-100"
              />
            </button>
            <.sortable_handle
              :if={@on_column_change && !@disabled && !lane.disabled && !lane.collapsed}
              for={@id}
              label={lane.label}
              class="-ms-1"
            />
            <span
              :if={lane.dot}
              aria-hidden="true"
              class={["size-2 shrink-0 rounded-full", lane.dot]}
            />
            <span class={[
              "truncate font-medium",
              lane.collapsed && "max-h-40 [writing-mode:vertical-rl]"
            ]}>
              {lane.label}
            </span>
            <span
              data-slot="kanban-count"
              data-state={lane.state}
              class="text-xs text-muted-foreground tabular-nums data-[state=over]:font-medium data-[state=over]:text-destructive"
            >
              <span aria-hidden="true">{lane.figure}</span>
              <span class="sr-only">{lane.spoken}</span>
            </span>
            <span
              :if={@column_action != [] && !lane.collapsed}
              class="ms-auto flex items-center gap-1"
            >
              {render_slot(@column_action, lane.column)}
            </span>
          </div>
          <ul
            id={"#{lane.id}-cards"}
            role="list"
            aria-label={lane.label}
            data-slot="kanban-cards"
            class={
              cn([
                "group/cards rounded-lg transition-colors",
                if(lane.collapsed,
                  do: "pointer-events-none absolute inset-0 data-move-over:bg-primary/10",
                  else: [
                    "relative flex min-h-16 grow flex-col overflow-x-hidden overflow-y-auto",
                    if(@size == "sm", do: "gap-1.5", else: "gap-2"),
                    if(@variant == "plain", do: "p-1", else: "px-2 pt-1 pb-2"),
                    @list_class
                  ]
                )
              ])
            }
            {lane.attrs}
          >
            <li
              :for={{card, value, label, fixed} <- lane.cards}
              :if={!lane.collapsed}
              id={item_id(@id, value)}
              data-slot="kanban-card"
              class={
                cn([
                  "relative flex shrink-0 items-start gap-2 rounded-md border bg-card text-card-foreground shadow-xs",
                  if(@size == "sm", do: "px-2.5 py-2", else: "p-3"),
                  @grab && !@disabled && !fixed && "cursor-grab select-none",
                  @card_class
                ])
              }
              {item_attrs(value, label, disabled: @disabled || fixed)}
            >
              <.sortable_handle
                :if={!@disabled && !fixed}
                for={@id}
                label={label}
                on_focus={@handle == "item"}
                class={
                  case @handle do
                    "start" -> "-ms-1.5 -mt-0.5"
                    "end" -> "order-last -me-1.5 -mt-0.5"
                    "item" -> nil
                  end
                }
              />
              <div class="min-w-0 flex-1">{render_slot(@card, card)}</div>
            </li>
            <li
              :if={lane.cards == [] && !lane.collapsed}
              id={"#{lane.id}-empty"}
              data-slot="kanban-empty"
              class="flex grow items-center justify-center rounded-md border border-dashed p-3 text-center text-xs text-muted-foreground group-has-[[data-move-stand]]/cards:hidden"
            >
              {if @empty == [],
                do: dgettext("moja_ui", "Nothing here."),
                else: render_slot(@empty, lane.column)}
            </li>
          </ul>
          <div
            :if={@column_footer != [] && !lane.collapsed}
            data-slot="kanban-column-footer"
            class="px-2 pb-2"
          >
            {render_slot(@column_footer, lane.column)}
          </div>
        </li>
      </ul>
    </.move_area>
    """
  end

  @doc """
  Puts the card of an `on_change` event at its new place, and gives back the columns.

  Nothing changes when the card or the column is not among yours. The limit of a column is
  not looked at: check it first if it is a rule.
  """
  @spec move([map()], map()) :: [map()]
  def move(columns, %{"item" => item, "to" => to, "index" => index}) when is_integer(index) do
    named = fn map, value -> to_string(get(map, :value)) == to_string(value) end
    card = columns |> Enum.flat_map(&cards/1) |> Enum.find(&named.(&1, item))

    if card && Enum.any?(columns, &named.(&1, to)) do
      for column <- columns do
        rest = Enum.reject(cards(column), &named.(&1, item))
        rest = if named.(column, to), do: List.insert_at(rest, max(index, 0), card), else: rest
        key = if Map.has_key?(column, "cards"), do: "cards", else: :cards
        Map.put(column, key, rest)
      end
    else
      columns
    end
  end

  # A column with everything the markup asks about it.
  defp lane(column, assigns) do
    value = to_string(get(column, :value))
    label = to_string(get(column, :label))
    cards = cards(column)
    count = length(cards)
    limit = get(column, :limit)
    collapsed = get(column, :collapsed) == true

    %{
      column: column,
      id: item_id("#{assigns.id}-column", value),
      value: value,
      label: label,
      collapsed: collapsed,
      disabled: get(column, :disabled) == true,
      dot: tone(get(column, :tone)),
      figure: if(limit, do: "#{count}/#{limit}", else: count),
      spoken: spoken(count, limit),
      state: if(limit && count > limit, do: "over"),
      cards: for(c <- cards, do: {c, get(c, :value), get(c, :label), get(c, :disabled) == true}),
      attrs:
        list_attrs(value,
          kind: "card",
          label: label,
          grab: if(assigns.handle == "item", do: "item"),
          on_move: assigns.on_change,
          target: assigns.target,
          full: assigns.when_full == "refuse" and is_integer(limit) and count >= limit,
          folded: collapsed,
          count: count
        )
    }
  end

  defp cards(column), do: get(column, :cards) || []

  defp tone(nil), do: nil

  defp tone(tone) do
    Map.get(@tones, to_string(tone)) ||
      raise ArgumentError,
            "kanban: unknown tone #{inspect(tone)}; use one of #{Enum.join(Map.keys(@tones), ", ")}"
  end

  defp spoken(count, nil), do: dngettext("moja_ui", "1 card", "%{count} cards", count)

  defp spoken(count, limit) do
    dngettext(
      "moja_ui",
      "1 card of at most %{limit}",
      "%{count} cards of at most %{limit}",
      count,
      limit: limit
    )
  end

  defp fold_label(%{collapsed: true, label: label}),
    do: dgettext("moja_ui", "Open %{label}", label: label)

  defp fold_label(%{label: label}), do: dgettext("moja_ui", "Fold %{label}", label: label)

  defp toggle(%JS{} = js, _target, _lane), do: js

  defp toggle(event, target, lane) do
    options = [value: %{value: lane.value, open: lane.collapsed}]
    JS.push(event, if(target, do: [target: target] ++ options, else: options))
  end

  defp get(map, key), do: Map.get(map, key, Map.get(map, Atom.to_string(key)))
end
