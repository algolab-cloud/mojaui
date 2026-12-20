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

  ## What comes from the browser

  Sort keys, pages and row keys arrive from the browser, so treat them as input.
  With `sort_keys`, any other key is ignored; give it whenever a key reaches a
  database query. A page that is not a positive number is ignored. The selected
  keys are only what the browser sent: check that the person may touch each row
  before a bulk action.
  """

  defstruct sort_by: nil,
            sort_dir: "asc",
            sort_keys: nil,
            page: 1,
            page_size: nil,
            selected: MapSet.new(),
            default_sort: {nil, "asc"}

  @type t :: %__MODULE__{
          sort_by: String.t() | nil,
          sort_dir: String.t(),
          sort_keys: [String.t()] | nil,
          page: pos_integer(),
          page_size: pos_integer() | nil,
          selected: MapSet.t(String.t()),
          default_sort: {String.t() | nil, String.t()}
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
  row when left out) and `:selected` (a list of row keys).
  """
  @spec new(keyword()) :: t()
  def new(opts \\ []) do
    query = struct!(__MODULE__, opts)

    %{
      query
      | selected: MapSet.new(query.selected, &to_string/1),
        default_sort: {query.sort_by, query.sort_dir}
    }
  end

  @doc """
  Sorts by a column: `%{"key" => key}` or the key. The sorted column changes
  direction, another one starts ascending. Both go back to page 1.
  """
  @spec sort(t(), map() | String.t()) :: t()
  def sort(%__MODULE__{} = query, %{"key" => key}), do: sort(query, key)

  def sort(%__MODULE__{} = query, key) when is_binary(key) do
    cond do
      not sort_key?(query, key) -> query
      query.sort_by != key -> %{query | sort_by: key, sort_dir: "asc", page: 1}
      query.sort_dir == "asc" -> %{query | sort_dir: "desc", page: 1}
      true -> %{query | sort_dir: "asc", page: 1}
    end
  end

  def sort(%__MODULE__{} = query, _params), do: query

  @doc """
  Goes to a page: `%{"page" => page}` or the number. A page past the end becomes
  the last one when the rows are paged.
  """
  @spec paginate(t(), map() | String.t() | integer()) :: t()
  def paginate(%__MODULE__{} = query, %{"page" => page}), do: paginate(query, page)

  def paginate(%__MODULE__{} = query, page) do
    case positive(page) do
      nil -> query
      page -> %{query | page: page}
    end
  end

  @doc """
  Changes the selection. `%{"id" => key}` switches one row. `%{"ids" => keys}`,
  from the box in the header, selects the rows of the page, or clears them when
  all of them are selected. `%{"none" => _}` clears everything.

  The selection holds across pages and sorts. Clear it yourself when a filter
  changes what the list holds.
  """
  @spec select(t(), map()) :: t()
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
      when is_binary(id) or is_integer(id) do
    id = to_string(id)

    selected =
      if MapSet.member?(selected, id),
        do: MapSet.delete(selected, id),
        else: MapSet.put(selected, id)

    %{query | selected: selected}
  end

  def select(%__MODULE__{} = query, _params), do: query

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

  @doc "The sort and the page as URL parameters, without page 1 or an unset sort."
  @spec to_params(t()) :: %{optional(String.t()) => String.t()}
  def to_params(%__MODULE__{} = query) do
    sort = if query.sort_by, do: %{"sort" => query.sort_by, "dir" => query.sort_dir}, else: %{}
    if query.page > 1, do: Map.put(sort, "page", to_string(query.page)), else: sort
  end

  @doc """
  Reads the sort and the page from URL parameters, as `to_params/1` writes them.
  Without `"page"` it is page 1, and without `"sort"` the sort is the one given to
  `new/1`, so Back to the first URL brings the first order back.
  """
  @spec put_params(t(), map()) :: t()
  def put_params(%__MODULE__{} = query, params) when is_map(params) do
    {sort_by, sort_dir} = query.default_sort
    query = %{query | page: 1, sort_by: sort_by, sort_dir: sort_dir}
    query = paginate(query, params["page"])
    key = params["sort"]

    if is_binary(key) and sort_key?(query, key),
      do: %{query | sort_by: key, sort_dir: if(params["dir"] == "desc", do: "desc", else: "asc")},
      else: query
  end

  @doc """
  Where the query's page falls in `total` rows: `page` (a page past the end is
  the last one), `page_count`, `page_size`, `offset`, and `first` and `last`, the
  row numbers to show a person.
  """
  @spec page_info(t(), non_neg_integer()) :: page_info()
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

    sorted =
      if query.sort_by,
        do: sort_rows(rows, value || (&default_value(&1, query.sort_by)), query.sort_dir),
        else: rows

    {Enum.slice(sorted, info.offset, info.page_size), info}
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

  defp default_value(row, key) when is_map(row) do
    case Enum.find(Map.keys(row), &(is_atom(&1) and Atom.to_string(&1) == key)) do
      nil -> Map.get(row, key)
      field -> Map.get(row, field)
    end
  end

  defp default_value(_row, _key), do: nil

  defp compare(%module{} = a, %module{} = b) do
    if Code.ensure_loaded?(module) and function_exported?(module, :compare, 2),
      do: module.compare(a, b),
      else: order(a, b)
  end

  defp compare(a, b) when is_binary(a) and is_binary(b),
    do: order(String.downcase(a), String.downcase(b))

  defp compare(a, b), do: order(a, b)

  defp order(a, b) when a < b, do: :lt
  defp order(a, b) when a > b, do: :gt
  defp order(_a, _b), do: :eq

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
