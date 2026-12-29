defmodule MojaUI.TableQuery do
  @moduledoc """
  The sort, the page and the selection of a `data_table`.

  Keep one in the LiveView's assigns and pass it as `query`. The table's headers,
  pager and checkboxes send `on_sort`, `on_page` and `on_select`; one call answers
  each:

      def mount(_params, _session, socket) do
        query = MojaUI.TableQuery.new(page_size: 10, sort_keys: ~w(name amount))
        {:ok, assign(socket, query: query)}
      end

      def handle_event("sort", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.sort(&1, params))}

      def handle_event("page", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.paginate(&1, params))}

      def handle_event("select", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.select(&1, params))}

  ## All the rows, or one page of them

  Given every row, the table sorts and pages them itself with `page/3`. For a
  long list, let the database do it: `page_info/2` turns the query and the count
  into a page that exists, with its `offset`. Then pass that page's rows and
  `total` to the table.

      info = MojaUI.TableQuery.page_info(query, Repo.aggregate(Call, :count))
      rows = Repo.all(from c in Call, limit: ^info.page_size, offset: ^info.offset)

  ## Rows that are gone

  The selection holds across pages, so it can hold a row that was deleted, or that
  a filter hides. `selected/1` gives those keys too. Cut them with `keep/2` before
  every bulk action, with the keys the list holds now:

      keys = query |> MojaUI.TableQuery.keep(Enum.map(invoices, & &1.id)) |> MojaUI.TableQuery.selected()

  When the database pages the list, the table sees one page and cannot tell which
  keys are gone. Ask with the list's own filters, each time the rows load and in
  the bulk action itself:

      selected = MojaUI.TableQuery.selected(query)
      query = MojaUI.TableQuery.keep(query, Repo.all(from c in filtered_calls, where: c.id in ^selected, select: c.id))

  ## In the URL

  `to_params/1` gives `%{"sort" => …, "dir" => …, "page" => …}`, leaving out page
  1 and an unset sort, and `put_params/2` reads them back in `handle_params/3`, keeping the
  selection. Links made with them survive a refresh and can be shared.

  The filters and the look of the table (`filter/2`, `view/2`) are in the URL too.
  The selection, the open rows and the values that are not saved are not.

  ## Groups, branches, pins and the look

  The same query holds what a person opened, pinned and chose to see. Each table
  event has one function that answers it:

  | Event of the table | Answer |
  |---|---|
  | `on_group` | `toggle_group/2` |
  | `on_branch` | `toggle_branch/2` |
  | `on_view` | `view/2` |
  | `on_filter` | `filter/2` |
  | `on_edit` | `edit/3` |
  | `on_window` | `window/2` |
  | `on_order` | `reorder/3`, on your rows and not on the query |

  `pin/2` answers a button of your own.

  ## A window on a long list

  `new(window: 40)` is for a list that scrolls and has no pages: the query holds which
  rows the page has now, and the table asks for others as a person scrolls. The rest is
  as with pages. `page_info/2` gives the `offset` and the `page_size` for the database:

      query = MojaUI.TableQuery.window(socket.assigns.query, params)
      info = MojaUI.TableQuery.page_info(query, Repo.aggregate(Call, :count))
      rows = Repo.all(from c in Call, order_by: c.id, limit: ^info.page_size, offset: ^info.offset)

  A sort or a filter goes back to the first row. `window(query, %{"first" => 500})` from
  your own code scrolls the table to that row, counted from 0.

  ## Values that are not saved yet

  `edit/3` checks a typed value with your function and keeps it as a draft, or
  keeps it with your message when the function refuses it. Nothing is stored for
  you: `changes/1` gives the drafts to the "Save" of your own, and `discard/1`
  forgets them.

      def handle_event("edit", params, socket),
        do: {:noreply, update(socket, :query, &MojaUI.TableQuery.edit(&1, params, fn
          _id, "stock", text -> check_stock(text)
          _id, _column, _text -> {:error, "This cannot be changed"}
        end))}

      def handle_event("save", _params, socket) do
        for {id, values} <- MojaUI.TableQuery.changes(socket.assigns.query), do: store(id, values)
        {:noreply, update(socket, :query, &MojaUI.TableQuery.discard/1)}
      end

  ## What comes from the browser

  Sort keys, pages and row keys arrive from the browser, so treat them as input.
  With `sort_keys`, any other key is ignored; give it whenever a key reaches a
  database query. A page that is not a positive number is ignored. The selected
  keys are only what the browser sent: check that the person may touch each row
  before a bulk action. The same holds for the row and the column of `edit/3`: the
  function you give it is the gate, so end it with a clause that refuses. With
  `filter_keys`, a filter on any other key is ignored.
  """

  defstruct sort_by: nil,
            sort_dir: "asc",
            sort_keys: nil,
            page: 1,
            page_size: nil,
            window: nil,
            window_moves: 0,
            unsort: false,
            selected: MapSet.new(),
            expanded: MapSet.new(),
            default_sort: {nil, "asc"},
            groups: {true, MapSet.new()},
            branches: {false, MapSet.new()},
            entered: nil,
            pins: %{},
            filters: %{},
            filter_keys: nil,
            columns: nil,
            size: nil,
            striped: nil,
            lines: nil,
            default_look: %{columns: nil, size: nil, striped: nil, lines: nil},
            widths: %{},
            drafts: %{},
            refused: %{},
            done: [],
            undone: []

  @look_params ~w(columns size striped lines)
  @looks [:columns, :size, :striped, :lines]
  # how many steps can be undone
  @steps 100
  @sizes ~w(default sm)
  @lines ~w(rows cells none)
  # how many rows a browser may ask for at once
  @window 10..300

  @type t :: %__MODULE__{
          sort_by: String.t() | nil,
          sort_dir: String.t(),
          sort_keys: [String.t()] | nil,
          page: pos_integer(),
          page_size: pos_integer() | nil,
          window: {non_neg_integer(), pos_integer()} | nil,
          window_moves: non_neg_integer(),
          unsort: boolean(),
          selected: MapSet.t(String.t()),
          expanded: MapSet.t(String.t()),
          default_sort: {String.t() | nil, String.t()},
          groups: {boolean(), MapSet.t(String.t())},
          branches: {boolean(), MapSet.t(String.t())},
          entered: {:group | :branch, String.t()} | nil,
          pins: %{optional(String.t()) => String.t()},
          filters: %{optional(String.t()) => {String.t(), String.t()}},
          filter_keys: [String.t()] | nil,
          columns: [{String.t(), boolean()}] | nil,
          size: String.t() | nil,
          striped: boolean() | nil,
          lines: String.t() | nil,
          default_look: map(),
          widths: %{optional(String.t()) => pos_integer()},
          drafts: %{optional(String.t()) => %{optional(String.t()) => term()}},
          refused: %{optional({String.t(), String.t()}) => {String.t(), String.t()}},
          done: [[map()]],
          undone: [[map()]]
        }

  @type page_info :: %{
          page: pos_integer(),
          page_count: pos_integer(),
          page_size: pos_integer(),
          offset: non_neg_integer(),
          first: non_neg_integer(),
          last: non_neg_integer(),
          total: non_neg_integer()
        }

  @doc """
  A new query.

  Options: `:sort_by` and `:sort_dir` (`"asc"` or `"desc"`), `:sort_keys` (the
  keys that may be sorted by, any when left out), `:page`, `:page_size` (every
  row when left out), `:selected` and `:expanded` (lists of row keys).

  `:groups` and `:branches` say how they start: `"open"`, `"closed"`, or a list of
  the open keys. Groups start open and branches closed. `:pins` is a map from a row
  key to `"top"` or `"bottom"`. `:filter_keys` are the columns that may be filtered,
  any when left out. `:columns` (as `view/2` writes it, `"name,-phone"`), `:size`,
  `:striped` and `:lines` are the look to start with, in place of the table's.

  `:window` is how many rows a long list starts with, in place of `:page_size`: see "A
  window on a long list". With `unsort: true` a third press on a heading takes the sort
  off, for a list that has an order of its own.
  """
  @spec new(keyword()) :: t()
  def new(opts \\ []) do
    query = struct!(__MODULE__, opts)
    query = %{query | columns: columns(query.columns)}

    %{
      query
      | window: if(is_integer(query.window), do: {0, query.window}, else: query.window),
        selected: MapSet.new(query.selected, &to_string/1),
        expanded: MapSet.new(query.expanded, &to_string/1),
        groups: openness(query.groups),
        branches: openness(query.branches),
        pins: Map.new(query.pins, fn {key, place} -> {to_string(key), place} end),
        default_sort: {query.sort_by, query.sort_dir},
        default_look: Map.take(query, @looks)
    }
  end

  # What is open by itself, and the keys that differ from it.
  defp openness({_open, %MapSet{}} = state), do: state
  defp openness("open"), do: {true, MapSet.new()}
  defp openness("closed"), do: {false, MapSet.new()}
  defp openness(keys) when is_list(keys), do: {false, MapSet.new(keys, &to_string/1)}

  @doc """
  Sorts by a column: `%{"key" => key}` or the key. The sorted column changes
  direction, another one starts ascending. Both go back to page 1. With `unsort: true`
  in `new/1` a third press takes the sort off.
  """
  @spec sort(t(), map() | String.t()) :: t()
  def sort(%__MODULE__{} = query, %{"key" => key}), do: sort(query, key)

  def sort(%__MODULE__{} = query, key) when is_binary(key) do
    cond do
      not sort_key?(query, key) -> query
      query.sort_by != key -> to_top(%{query | sort_by: key, sort_dir: "asc"})
      query.sort_dir == "asc" -> to_top(%{query | sort_dir: "desc"})
      query.unsort -> to_top(%{query | sort_by: nil, sort_dir: "asc"})
      true -> to_top(%{query | sort_dir: "asc"})
    end
  end

  def sort(%__MODULE__{} = query, _params), do: query

  # The list is another one now, so it starts at its beginning.
  defp to_top(query), do: move_window(%{query | page: 1, entered: nil}, 0)

  defp move_window(%{window: nil} = query, _first), do: query

  defp move_window(%{window: {_offset, size}} = query, first),
    do: %{query | window: {even(first), size}, window_moves: query.window_moves + 1}

  # Stripes count the rows of the page, so a window starts at an even one.
  defp even(first), do: first - rem(first, 2)

  @doc """
  Moves the window of a long list, from the table's `on_window`: `%{"first" => first,
  "count" => count}`. A count from the browser is held between 10 and 300.

  Without `"count"` it is a move of your own: the table scrolls to that row, from 0.
  """
  @spec window(t(), map()) :: t()
  def window(%__MODULE__{window: {_, _}} = query, %{"first" => first, "count" => count})
      when is_integer(first) and first >= 0 and is_integer(count) do
    count = count |> max(@window.first) |> min(@window.last)
    %{query | window: {even(first), count}, entered: nil}
  end

  def window(%__MODULE__{window: {_, _}} = query, %{"first" => first} = params)
      when is_integer(first) and first >= 0 and not is_map_key(params, "count"),
      do: move_window(query, first)

  def window(%__MODULE__{} = query, _params), do: query

  @doc """
  Goes to a page: `%{"page" => page}` or the number. A page past the end becomes
  the last one when the rows are paged.
  """
  @spec paginate(t(), map() | String.t() | integer()) :: t()
  def paginate(%__MODULE__{} = query, %{"page" => page}), do: paginate(query, page)

  def paginate(%__MODULE__{} = query, page) do
    case positive(page) do
      nil -> query
      page -> %{query | page: page, entered: nil}
    end
  end

  @doc """
  Changes the selection. `%{"id" => key}` switches one row. `%{"ids" => keys}`,
  from the box in the header, selects the rows of the page, or clears them when
  all of them are selected. `%{"none" => _}` clears everything.

  The selection holds across pages and sorts. Clear it yourself when a filter
  changes what the list holds.

  In a table with a window the box in the header sends `%{"all" => _}` for the whole
  list, which only you know: answer it with `select/3`.
  """
  @spec select(t(), map()) :: t()
  def select(%__MODULE__{}, %{"all" => _}) do
    raise ArgumentError,
          "the box in the header of a table with a window chooses every row of the list: " <>
            "answer `on_select` with `MojaUI.TableQuery.select(query, params, keys)`"
  end

  def select(%__MODULE__{} = query, %{"none" => _}), do: %{query | selected: MapSet.new()}

  def select(%__MODULE__{selected: selected} = query, %{"ids" => ids}) do
    ids = ids |> decode_ids() |> MapSet.new()

    selected =
      if MapSet.size(ids) > 0 and MapSet.subset?(ids, selected),
        do: MapSet.difference(selected, ids),
        else: MapSet.union(selected, ids)

    %{query | selected: selected}
  end

  def select(%__MODULE__{selected: selected} = query, %{"id" => id})
      when is_binary(id) or is_integer(id),
      do: %{query | selected: switch(selected, to_string(id))}

  def select(%__MODULE__{} = query, _params), do: query

  @doc """
  As `select/2`, for a table with a window. `keys` are the keys of the whole list, or a
  function that gives them, which is called only for the box in the header.
  """
  @spec select(t(), map(), Enumerable.t() | (-> Enumerable.t())) :: t()
  def select(%__MODULE__{} = query, %{"all" => _}, keys) do
    keys = if is_function(keys, 0), do: keys.(), else: keys
    select(query, %{"ids" => Enum.map(keys, &to_string/1)})
  end

  def select(%__MODULE__{} = query, params, _keys), do: select(query, params)

  @doc """
  Opens the detail of a row, or closes it when it is open: `%{"id" => key}`, from
  the table's `on_expand`. Several rows may be open, also across pages and sorts.
  """
  @spec expand(t(), map()) :: t()
  def expand(%__MODULE__{expanded: expanded} = query, %{"id" => id})
      when is_binary(id) or is_integer(id),
      do: %{query | expanded: switch(expanded, to_string(id))}

  def expand(%__MODULE__{} = query, _params), do: query

  @doc "Whether the detail of the row with `key` is open."
  @spec expanded?(t(), term()) :: boolean()
  def expanded?(%__MODULE__{expanded: expanded}, key),
    do: MapSet.member?(expanded, to_string(key))

  @doc """
  Opens or closes a group: `%{"group" => key}`, from the table's `on_group`.
  `%{"all" => "open"}` and `%{"all" => "closed"}` do it to every group.
  """
  @spec toggle_group(t(), map()) :: t()
  def toggle_group(%__MODULE__{} = query, %{"all" => all}) when all in ~w(open closed),
    do: %{query | groups: openness(all), entered: nil}

  def toggle_group(%__MODULE__{} = query, %{"group" => key}) when is_binary(key),
    do: toggle(query, :groups, :group, key)

  def toggle_group(%__MODULE__{} = query, _params), do: query

  @doc "Whether the group with `key` is open."
  @spec group_open?(t(), term()) :: boolean()
  def group_open?(%__MODULE__{groups: state}, key), do: open?(state, to_string(key))

  @doc """
  Opens or closes the rows under a row: `%{"id" => key}`, from the table's
  `on_branch`. `%{"all" => "open"}` and `%{"all" => "closed"}` do it to every row.
  """
  @spec toggle_branch(t(), map()) :: t()
  def toggle_branch(%__MODULE__{} = query, %{"all" => all}) when all in ~w(open closed),
    do: %{query | branches: openness(all), entered: nil}

  def toggle_branch(%__MODULE__{} = query, %{"id" => id}) when is_binary(id) or is_integer(id),
    do: toggle(query, :branches, :branch, to_string(id))

  def toggle_branch(%__MODULE__{} = query, _params), do: query

  @doc "Whether the rows under the row with `key` show."
  @spec branch_open?(t(), term()) :: boolean()
  def branch_open?(%__MODULE__{branches: state}, key), do: open?(state, to_string(key))

  defp open?({open, others}, key), do: open != MapSet.member?(others, key)

  # `entered` is what was opened last: only its rows come in with movement.
  defp toggle(query, field, kind, key) do
    {open, others} = state = Map.fetch!(query, field)
    entered = if open?(state, key), do: nil, else: {kind, key}
    query |> Map.put(field, {open, switch(others, key)}) |> Map.put(:entered, entered)
  end

  @doc """
  Pins a row: `%{"id" => key, "to" => "top"}`, `"bottom"`, or `"none"` to let it go.
  For a button of your own, such as one in `:action`.
  """
  @spec pin(t(), map()) :: t()
  def pin(%__MODULE__{} = query, %{"id" => id, "to" => to})
      when is_binary(id) or is_integer(id) do
    case to do
      place when place in ~w(top bottom) ->
        %{query | pins: Map.put(query.pins, to_string(id), place)}

      "none" ->
        %{query | pins: Map.delete(query.pins, to_string(id))}

      _ ->
        query
    end
  end

  def pin(%__MODULE__{} = query, _params), do: query

  @doc "Where the row with `key` is pinned: `\"top\"`, `\"bottom\"` or `nil`."
  @spec pinned(t(), term()) :: String.t() | nil
  def pinned(%__MODULE__{pins: pins}, key), do: Map.get(pins, to_string(key))

  @doc """
  Filters by the row of fields under the headings: `%{"filter" => %{key => %{"has" =>
  text}}}`, or `"is"` in place of `"has"` for a whole value. A blank one goes away.
  The list starts at page 1 again.

  With every row in `rows` the table filters them itself. A database list reads
  `query.filters`, a map from a key to `{"has", text}` or `{"is", value}`.
  """
  @spec filter(t(), map()) :: t()
  def filter(%__MODULE__{} = query, %{"filter" => filters}) when is_map(filters) do
    filters =
      for {key, rule} <- filters, reduce: query.filters do
        kept -> put_filter(query, kept, key, rule)
      end

    if filters == query.filters,
      do: query,
      else: to_top(%{query | filters: filters})
  end

  def filter(%__MODULE__{} = query, %{"clear" => _}), do: to_top(%{query | filters: %{}})

  def filter(%__MODULE__{} = query, _params), do: query

  defp put_filter(query, filters, key, rule) do
    with true <- query.filter_keys == nil or key in query.filter_keys,
         true <- is_map(rule),
         [{how, value}] when how in ~w(has is) and is_binary(value) <- Map.to_list(rule) do
      if String.trim(value) == "",
        do: Map.delete(filters, key),
        else: Map.put(filters, key, {how, value})
    else
      _ -> filters
    end
  end

  @doc """
  The rows that the filters let through. `"has"` looks for the text anywhere,
  without regard to case; `"is"` compares the whole value as text.

  `fields` gives, for a filter's key, the key or the function that reads the value
  of a row. By default it is the row's own key with that name.
  """
  @spec matching(t(), [row], map()) :: [row] when row: term()
  def matching(%__MODULE__{filters: filters}, rows, fields \\ %{}) when is_list(rows) do
    tests =
      for {key, {how, wanted}} <- filters do
        {reader(fields[key], key), how, if(how == "has", do: fold(wanted), else: wanted)}
      end

    Enum.filter(rows, fn row ->
      Enum.all?(tests, fn {read, how, wanted} ->
        value = row |> read.() |> to_string()
        if how == "has", do: String.contains?(fold(value), wanted), else: value == wanted
      end)
    end)
  end

  defp fold(text), do: text |> String.trim() |> String.downcase()

  defp reader(field, _key) when is_function(field, 1), do: field
  defp reader(nil, key), do: &default_value(&1, key)
  defp reader(field, _key), do: &Map.get(&1, field)

  @doc """
  Changes what a person sees of the table, from its `on_view`:

    * `"columns"`: every column's key in order, with `-` before a hidden one:
      `"name,-phone,amount"`. An empty text goes back to the table's own.
    * `"size"`, `"striped"` and `"lines"`, as the attributes of the table.
    * `"widths"`: a map from a column's key to its width in px.
    * `"reset"`: back to the look given to `new/1`.

  Anything else is ignored.
  """
  @spec view(t(), map()) :: t()
  def view(%__MODULE__{} = query, %{"reset" => _}),
    do: query |> Map.merge(query.default_look) |> Map.put(:widths, %{})

  def view(%__MODULE__{} = query, params) when is_map(params),
    do: Enum.reduce(params, query, &put_look/2)

  defp put_look({"columns", text}, query) when is_binary(text),
    do: %{query | columns: columns(text)}

  defp put_look({"size", size}, query) when size in @sizes, do: %{query | size: size}
  defp put_look({"lines", lines}, query) when lines in @lines, do: %{query | lines: lines}

  defp put_look({"striped", striped}, query) when striped in ~w(true false),
    do: %{query | striped: striped == "true"}

  defp put_look({"widths", widths}, query) when is_map(widths) do
    widths =
      for {key, width} <- widths, is_number(width), into: query.widths do
        {key, width |> round() |> max(40) |> min(2000)}
      end

    %{query | widths: widths}
  end

  defp put_look(_param, query), do: query

  defp columns(nil), do: nil
  defp columns(list) when is_list(list), do: list

  defp columns(text) when is_binary(text) do
    columns =
      for part <- String.split(text, ",", trim: true) do
        case part do
          "-" <> key -> {URI.decode_www_form(key), false}
          key -> {URI.decode_www_form(key), true}
        end
      end

    if columns == [], do: nil, else: Enum.uniq_by(columns, &elem(&1, 0))
  end

  @doc "The text of `view/2`'s `\"columns\"` for a list of `{key, shown?}`."
  @spec columns_text([{String.t(), boolean()}] | nil) :: String.t()
  def columns_text(nil), do: ""

  def columns_text(columns) do
    Enum.map_join(columns, ",", fn {key, shown?} ->
      # a key that starts with `-` would read as a hidden one
      key = key |> URI.encode_www_form() |> String.replace_prefix("-", "%2D")
      if shown?, do: key, else: "-" <> key
    end)
  end

  @doc """
  The columns `keys` in the order a person chose, each `{key, shown?}`. A column the
  choice does not know comes last and shows; a key that is no column is dropped.
  """
  @spec arrange(t(), [String.t()]) :: [{String.t(), boolean()}]
  def arrange(%__MODULE__{columns: chosen}, keys) do
    known = Enum.filter(chosen || [], fn {key, _shown?} -> key in keys end)
    known ++ for(key <- keys, not List.keymember?(known, key, 0), do: {key, true})
  end

  @doc """
  Takes a value typed in a cell, from the table's `on_edit`: `%{"id" => key, "column" =>
  column, "value" => text}`, or a list of such maps under `"cells"`.

  `check` gets the row's key, the column's key and the text, and answers `{:ok,
  value}`, the value to keep as a draft, or `{:error, message}`: the cell then keeps
  the text and shows the message. A switch that is off sends `"false"`.

  When `"was"`, the value before any draft, is what was typed, the draft goes away.
  """
  @spec edit(
          t(),
          map(),
          (String.t(), String.t(), String.t() -> {:ok, term()} | {:error, String.t()})
        ) :: t()
  def edit(%__MODULE__{} = query, %{"cells" => cells}, check) when is_list(cells) do
    # one step to go back, with the text of each cell before it
    step = for %{"id" => _, "column" => _, "before" => _} = cell <- cells, do: cell
    query = edit_cells(query, cells, check)

    if step == [],
      do: query,
      else: %{query | done: Enum.take([step | query.done], @steps), undone: []}
  end

  def edit(%__MODULE__{} = query, %{"id" => id, "column" => column} = params, check)
      when (is_binary(id) or is_integer(id)) and is_binary(column) do
    id = to_string(id)

    case params["value"] || "false" do
      text when not is_binary(text) ->
        query

      text ->
        query = forget(query, id, column)
        answer = if text != params["was"], do: check.(id, column, text)

        case answer do
          nil -> query
          {:ok, value} -> put_draft(query, id, column, value)
          {:error, message} -> put_refused(query, id, column, text, message)
        end
    end
  end

  def edit(%__MODULE__{} = query, _params, _check), do: query

  defp edit_cells(query, cells, check), do: Enum.reduce(cells, query, &edit(&2, &1, check))

  @doc """
  Goes back one step of cells changed together, or forward again: `%{"way" => "undo"}`
  or `"redo"`, from the `on_undo` of a `spreadsheet`. `check` is asked again for each
  cell, so a value that is no longer allowed is refused here too.
  """
  @spec undo(
          t(),
          map(),
          (String.t(), String.t(), String.t() -> {:ok, term()} | {:error, String.t()})
        ) :: t()
  def undo(%__MODULE__{done: [step | rest]} = query, %{"way" => "undo"}, check) do
    back = for cell <- step, do: Map.put(cell, "value", cell["before"])
    %{edit_cells(query, back, check) | done: rest, undone: [step | query.undone]}
  end

  def undo(%__MODULE__{undone: [step | rest]} = query, %{"way" => "redo"}, check),
    do: %{edit_cells(query, step, check) | done: [step | query.done], undone: rest}

  def undo(%__MODULE__{} = query, _params, _check), do: query

  @doc """
  Refuses a value that was a draft, with a message, for what only the save finds out.
  """
  @spec refuse(t(), term(), String.t(), String.t()) :: t()
  def refuse(%__MODULE__{} = query, id, column, message) do
    id = to_string(id)

    case query.drafts do
      %{^id => %{^column => value}} ->
        query |> forget(id, column) |> put_refused(id, column, to_string(value), message)

      _ ->
        query
    end
  end

  defp put_draft(query, id, column, value) do
    values = query.drafts |> Map.get(id, %{}) |> Map.put(column, value)
    %{query | drafts: Map.put(query.drafts, id, values)}
  end

  defp put_refused(query, id, column, text, message),
    do: %{query | refused: Map.put(query.refused, {id, column}, {text, message})}

  defp forget(query, id, column) do
    values = query.drafts |> Map.get(id, %{}) |> Map.delete(column)

    drafts =
      if values == %{},
        do: Map.delete(query.drafts, id),
        else: Map.put(query.drafts, id, values)

    %{query | drafts: drafts, refused: Map.delete(query.refused, {id, column})}
  end

  @doc """
  The values that are not saved: `%{"7" => %{"stock" => 12}}`. A refused value is not
  among them.
  """
  @spec changes(t()) :: %{optional(String.t()) => %{optional(String.t()) => term()}}
  def changes(%__MODULE__{drafts: drafts}), do: drafts

  @doc "Whether no value is refused, so that everything a person typed can be saved."
  @spec valid?(t()) :: boolean()
  def valid?(%__MODULE__{refused: refused}), do: refused == %{}

  @doc "Forgets the values that are not saved, of every row or of one. Call it after a save too."
  @spec discard(t()) :: t()
  def discard(%__MODULE__{} = query), do: %{query | drafts: %{}, refused: %{}}

  @spec discard(t(), term()) :: t()
  def discard(%__MODULE__{} = query, id) do
    id = to_string(id)

    %{
      query
      | drafts: Map.delete(query.drafts, id),
        refused: Map.reject(query.refused, fn {{row, _column}, _} -> row == id end)
    }
  end

  defp switch(set, key),
    do: if(MapSet.member?(set, key), do: MapSet.delete(set, key), else: MapSet.put(set, key))

  @doc """
  Keeps only the selected keys that are in `keys`, the keys of the rows that exist
  now. A row that was deleted or filtered out, or a key the browser made up, is
  dropped. Call it before `selected/1` in a bulk action, and after the rows change.
  """
  @spec keep(t(), Enumerable.t()) :: t()
  def keep(%__MODULE__{selected: selected} = query, keys) do
    present = MapSet.new(keys, &to_string/1)
    %{query | selected: MapSet.intersection(selected, present)}
  end

  @doc "The selected row keys, sorted."
  @spec selected(t()) :: [String.t()]
  def selected(%__MODULE__{selected: selected}), do: Enum.sort(selected)

  @doc "Whether the row with `key` is selected."
  @spec selected?(t(), term()) :: boolean()
  def selected?(%__MODULE__{selected: selected}, key),
    do: MapSet.member?(selected, to_string(key))

  @doc """
  The sort, the page, the filters and the look as URL parameters, without page 1, an
  unset sort or a look that is still the one of `new/1`.
  """
  @spec to_params(t()) :: %{optional(String.t()) => String.t()}
  def to_params(%__MODULE__{} = query) do
    sort = if query.sort_by, do: %{"sort" => query.sort_by, "dir" => query.sort_dir}, else: %{}
    params = if query.page > 1, do: Map.put(sort, "page", to_string(query.page)), else: sort

    params =
      for {key, {how, value}} <- query.filters, into: params, do: {"filter.#{how}.#{key}", value}

    for name <- @looks,
        query |> Map.fetch!(name) |> Kernel.!=(query.default_look[name]),
        into: params do
      value = Map.fetch!(query, name)
      {to_string(name), if(name == :columns, do: columns_text(value), else: to_string(value))}
    end
  end

  @doc """
  Reads the sort, the page, the filters and the look from URL parameters, as
  `to_params/1` writes them.
  Without `"page"` it is page 1, and without `"sort"` the sort is the one given to
  `new/1`, so Back to the first URL brings the first order back.
  """
  @spec put_params(t(), map()) :: t()
  def put_params(%__MODULE__{} = before, params) when is_map(params) do
    query = %{read_params(before, params) | window_moves: before.window_moves}
    same = [:sort_by, :sort_dir, :filters]

    # Only another list goes back to its first row, not another look at it.
    if Map.take(query, same) == Map.take(before, same),
      do: %{query | window: before.window},
      else: move_window(query, 0)
  end

  defp read_params(query, params) do
    {sort_by, sort_dir} = query.default_sort
    query = %{query | sort_by: sort_by, sort_dir: sort_dir, filters: %{}}
    query = query |> Map.merge(query.default_look) |> view(Map.take(params, @look_params))
    query = params |> Enum.reduce(query, &read_filter/2) |> Map.put(:page, 1)
    query = paginate(query, params["page"])
    key = params["sort"]

    if is_binary(key) and sort_key?(query, key),
      do: %{query | sort_by: key, sort_dir: if(params["dir"] == "desc", do: "desc", else: "asc")},
      else: query
  end

  defp read_filter({"filter." <> rest, value}, query) do
    case String.split(rest, ".", parts: 2) do
      [how, key] -> filter(query, %{"filter" => %{key => %{how => value}}})
      _ -> query
    end
  end

  defp read_filter(_param, query), do: query

  @doc """
  Where the query's page falls in `total` rows: `page` (a page past the end is
  the last one), `page_count`, `page_size`, `offset`, and `first` and `last`, the
  row numbers to show a person.

  With a `:window` in place of pages there is one page, and `offset` and `page_size` are
  the rows of the window.
  """
  @spec page_info(t(), non_neg_integer()) :: page_info()
  def page_info(%__MODULE__{window: {offset, size}}, total)
      when is_integer(total) and total >= 0 do
    # past the end, when the list became shorter, it is the last rows
    offset = if offset < total, do: offset, else: even(max(total - size, 0))

    %{
      page: 1,
      page_count: 1,
      page_size: size,
      offset: offset,
      first: if(total == 0, do: 0, else: offset + 1),
      last: min(offset + size, total),
      total: total
    }
  end

  def page_info(%__MODULE__{} = query, total) when is_integer(total) and total >= 0 do
    size = query.page_size || max(total, 1)
    page_count = max(1, ceil(total / size))
    page = min(query.page, page_count)
    offset = (page - 1) * size

    %{
      page: page,
      page_count: page_count,
      page_size: size,
      offset: offset,
      first: if(total == 0, do: 0, else: offset + 1),
      last: min(offset + size, total),
      total: total
    }
  end

  @doc """
  Sorts and pages a list of rows. Returns the rows of the page and its
  `page_info/2`.

  `value` gives what a row is sorted by. By default it is the row's own key named
  like the sort key (an atom or a string). Text is compared without regard to
  case, a struct with a `compare/2` (`Date`, `DateTime`, `Decimal`) by it, and a
  row with no value comes last in both directions. Equal rows keep their order.
  """
  @spec page(t(), [row], (row -> term()) | nil) :: {[row], page_info()} when row: term()
  def page(%__MODULE__{} = query, rows, value \\ nil) when is_list(rows) do
    info = page_info(query, length(rows))
    {query |> order(rows, value) |> Enum.slice(info.offset, info.page_size), info}
  end

  @doc "Sorts a list of rows as `page/3` does, without cutting a page from it."
  @spec order(t(), [row], (row -> term()) | nil) :: [row] when row: term()
  def order(%__MODULE__{} = query, rows, value \\ nil) when is_list(rows) do
    if query.sort_by,
      do: sort_rows(rows, value || (&default_value(&1, query.sort_by)), query.sort_dir),
      else: rows
  end

  @doc """
  Puts a row in another place, from the table's `on_order`. `rows` is your whole list, in
  its own order:

      def handle_event("order", params, socket),
        do: {:noreply, update(socket, :tasks, &MojaUI.TableQuery.reorder(&1, params))}

  `params` holds `"item"`, the key of the row; `"before"` and `"after"`, the keys of the rows
  that then follow it and stand above it, or nil; `"index"`, its place from 0; and `"parent"`,
  the row that it is under, or nil. The row goes next to its neighbour, so it is right too
  when the table shows one page or a filtered list. Keys that are not in the list change
  nothing.

  Options: `:key`, the field or the function that gives a row's key (`:id`), and `:children`,
  the field with the rows under a row. A row stays under its own parent.
  """
  @spec reorder([row], map(), keyword()) :: [row] when row: term()
  def reorder(rows, params, opts \\ [])

  def reorder(rows, %{"item" => item} = params, opts) when is_list(rows) do
    read = opts[:key] || :id
    key = if is_function(read, 1), do: read, else: &Map.fetch!(&1, read)
    under(rows, params["parent"], opts[:children], key, &put_row(&1, item, params, key))
  end

  def reorder(rows, _params, _opts) when is_list(rows), do: rows

  # Changes the list of rows under `parent`, wherever it is.
  defp under(rows, nil, _children, _key, change), do: change.(rows)
  defp under(rows, _parent, nil, _key, _change), do: rows

  defp under(rows, parent, children, key, change) do
    for row <- rows do
      case Map.get(row, children) do
        [_ | _] = kids ->
          kids =
            if same_key?(key.(row), parent),
              do: change.(kids),
              else: under(kids, parent, children, key, change)

          Map.put(row, children, kids)

        _ ->
          row
      end
    end
  end

  defp put_row(rows, item, params, key) do
    at = fn list, wanted -> wanted && Enum.find_index(list, &same_key?(key.(&1), wanted)) end

    with from when from != nil <- at.(rows, item),
         {row, rest} = List.pop_at(rows, from),
         to when to != nil <- place(rest, at, params) do
      List.insert_at(rest, to, row)
    else
      _ -> rows
    end
  end

  defp place(rest, at, params) do
    cond do
      before = at.(rest, params["before"]) -> before
      above = at.(rest, params["after"]) -> above + 1
      params["before"] || params["after"] -> nil
      is_integer(params["index"]) -> params["index"] |> max(0) |> min(length(rest))
      true -> nil
    end
  end

  defp same_key?(key, wanted), do: to_string(key) == wanted

  @doc false
  # The row's own value under a key that came as text.
  def value(row, key), do: default_value(row, key)

  @doc false
  # The row with a draft in place of its value. A key it does not have is left out.
  def put_value(row, field, value) do
    case row_key(row, field) do
      nil -> row
      key -> Map.put(row, key, value)
    end
  end

  defp sort_rows(rows, value, dir) do
    {blank, filled} =
      rows |> Enum.map(&{value.(&1), &1}) |> Enum.split_with(&(elem(&1, 0) == nil))

    wrong = if dir == "desc", do: :lt, else: :gt

    filled
    |> Enum.sort_by(&elem(&1, 0), &(compare(&1, &2) != wrong))
    |> Enum.concat(blank)
    |> Enum.map(&elem(&1, 1))
  end

  defp default_value(row, key) when is_map(row), do: Map.get(row, row_key(row, key))
  defp default_value(_row, _key), do: nil

  defp row_key(row, key) when is_atom(key), do: if(Map.has_key?(row, key), do: key)

  defp row_key(row, key) do
    Enum.find(Map.keys(row), &(is_atom(&1) and Atom.to_string(&1) == key)) ||
      if(Map.has_key?(row, key), do: key)
  end

  defp compare(%module{} = a, %module{} = b) do
    if Code.ensure_loaded?(module) and function_exported?(module, :compare, 2),
      do: module.compare(a, b),
      else: by_order(a, b)
  end

  defp compare(a, b) when is_binary(a) and is_binary(b),
    do: by_order(String.downcase(a), String.downcase(b))

  defp compare(a, b), do: by_order(a, b)

  defp by_order(a, b) when a < b, do: :lt
  defp by_order(a, b) when a > b, do: :gt
  defp by_order(_a, _b), do: :eq

  defp sort_key?(%{sort_keys: nil}, _key), do: true
  defp sort_key?(%{sort_keys: keys}, key), do: key in keys

  defp positive(page) when is_integer(page) and page > 0, do: page

  defp positive(page) when is_binary(page) do
    case Integer.parse(page) do
      {number, ""} when number > 0 -> number
      _ -> nil
    end
  end

  defp positive(_page), do: nil

  # The header box sends its keys as a JSON list in one `phx-value-ids`, since a
  # `phx-value-*` is text.
  defp decode_ids(json) when is_binary(json) do
    case Phoenix.json_library().decode(json) do
      {:ok, ids} when is_list(ids) -> decode_ids(ids)
      _ -> []
    end
  end

  defp decode_ids(ids) when is_list(ids),
    do: for(id <- ids, is_binary(id) or is_integer(id), do: to_string(id))

  defp decode_ids(_ids), do: []
end
