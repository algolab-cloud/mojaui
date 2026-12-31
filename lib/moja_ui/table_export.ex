defmodule MojaUI.TableExport do
  @moduledoc """
  The rows of a table as a file: Excel or CSV.

  `data_table` with `on_export` has an "Export" button that sends the kind of file and which
  rows a person wants. Your answer chooses the rows and the columns, and the browser saves
  the file:

      <.data_table id="orders" … query={@query} on_export="export">

      def handle_event("export", params, socket) do
        %{orders: orders, query: query} = socket.assigns

        columns = [
          %{key: "number", label: "Order"},
          %{key: "customer", label: "Customer", value: & &1.customer.name},
          %{key: "total", label: "Total"}
        ]

        rows = TableExport.rows(orders, query, params, columns)
        columns = TableExport.columns(columns, query)
        {:noreply, TableExport.push(socket, params, rows, columns, name: "orders")}
      end

  For a list in a database read the rows there, with `query.filters`, `query.sort_by` and
  `MojaUI.TableQuery.selected/1`, in place of `rows/4`. Check there, too, what this person may
  see: an export is a read of the whole list.

  ## Columns

  A list of maps: `key`; `label`, the heading; and `value`, a function from a row to what
  stands in the cell, or else the row's value under `key`.

  A value keeps its kind in Excel: a number (also a `Decimal`) can be added up, `Date`,
  `NaiveDateTime` and `DateTime` can be sorted, `true` and `false` are answers. So give the
  number and not "12,500 TZS". `nil` is an empty cell and anything else is text.

  ## Long lists

  `push/5` sends the file through the socket of the page, which is good for up to some tens of
  thousands of rows. For more, link to a controller and send a CSV file in parts, as the rows
  come from the database:

      conn = conn |> put_resp_content_type("text/csv") |> send_chunked(200)

      Repo.transaction(fn ->
        for part <- Repo.stream(orders) |> TableExport.csv_stream(columns), reduce: conn do
          conn -> conn |> chunk(part) |> elem(1)
        end
      end)

  ## Text that is a formula

  A spreadsheet runs a cell of a CSV file that starts with `=`, `+`, `-` or `@`, and a person
  can type such a text into your form. It gets a `'` in front, which shows it as text. An Excel
  file needs none, since it says that the cell is text.
  """

  alias MojaUI.TableQuery

  @type column :: %{
          required(:key) => String.t(),
          optional(:label) => String.t(),
          optional(:value) => (term() -> term())
        }

  @types %{
    "csv" => "text/csv;charset=utf-8",
    "xlsx" => "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
  }

  # Excel holds no more in one sheet, and no more letters in one cell.
  @most_rows 1_048_576
  @most_letters 32_767

  @doc """
  The rows that a person asked for, from the whole list: `"rows" => "selected"` gives the
  chosen ones, and else those that the filters let through. Both are sorted as the table is.

  Options: `:row_key`, as in the table, and `:fields`, as in `MojaUI.TableQuery.matching/3`.
  """
  @spec rows([term()], TableQuery.t(), map(), [column()], keyword()) :: [term()]
  def rows(rows, %TableQuery{} = query, params, columns \\ [], opts \\ []) when is_list(rows) do
    row_key = opts[:row_key] || (&TableQuery.value(&1, "id"))
    sorted = Enum.find(columns, &(&1.key == query.sort_by))

    rows = TableQuery.matching(query, rows, opts[:fields] || %{})

    rows =
      if params["rows"] == "selected",
        do: Enum.filter(rows, &TableQuery.selected?(query, row_key.(&1))),
        else: rows

    TableQuery.order(query, rows, sorted[:value])
  end

  @doc "The columns as a person arranged them in \"Table view\": only those that show, in their order."
  @spec columns([column()], TableQuery.t() | nil) :: [column()]
  def columns(columns, %TableQuery{columns: [_ | _]} = query) do
    by_key = Map.new(columns, &{&1.key, &1})

    for {key, true} <- TableQuery.arrange(query, Enum.map(columns, & &1.key)),
        do: Map.fetch!(by_key, key)
  end

  def columns(columns, _query), do: columns

  @doc """
  Makes the file and gives it to the browser, which saves it. `params` are those of the
  table's `on_export`: they say which table asked, and `"format"`, `"xlsx"` or `"csv"`.

  Options: `:name`, the name of the file without its ending (`"table"`), and those of
  `csv/3` and `xlsx/3`.
  """
  @spec push(Phoenix.LiveView.Socket.t(), map(), Enumerable.t(), [column()], keyword()) ::
          Phoenix.LiveView.Socket.t()
  def push(socket, params, rows, columns, opts \\ []) do
    {name, opts} = Keyword.pop(opts, :name, "table")
    format = if params["format"] == "csv", do: "csv", else: "xlsx"
    rows = Enum.to_list(rows)

    file =
      if format == "csv",
        do: IO.iodata_to_binary(csv(rows, columns, opts)),
        else: xlsx(rows, columns, opts)

    Phoenix.LiveView.push_event(socket, "moja:table-export", %{
      table: params["table"],
      name: "#{name}.#{format}",
      type: @types[format],
      rows: length(rows),
      data: Base.encode64(file)
    })
  end

  @doc """
  The rows as CSV, in UTF-8 with the mark that Excel needs to read letters such as `é`.

  Options: `:separator`, `","` when left out. Excel in a language that writes `1,5` for one and
  a half expects `";"`.
  """
  @spec csv(Enumerable.t(), [column()], keyword()) :: iodata()
  def csv(rows, columns, opts \\ []), do: rows |> csv_stream(columns, opts) |> Enum.to_list()

  @doc "As `csv/3`, but a stream of parts, for a list that should not be in memory at once."
  @spec csv_stream(Enumerable.t(), [column()], keyword()) :: Enumerable.t()
  def csv_stream(rows, columns, opts \\ []) do
    separator = opts[:separator] || ","
    line = fn cells -> [Enum.intersperse(cells, separator), "\r\n"] end
    readers = Enum.map(columns, &reader/1)

    body =
      Stream.map(rows, fn row ->
        line.(for read <- readers, do: csv_cell(read.(row), separator))
      end)

    Stream.concat([["\uFEFF", line.(for c <- columns, do: csv_cell(label(c), separator))]], body)
  end

  @doc """
  The rows as an Excel file, a binary. The headings stay in view and have a filter, and each
  column is as wide as its content.

  Options: `:sheet`, the name of the sheet, and `:rtl`, for a sheet that starts at the right.
  """
  @spec xlsx(Enumerable.t(), [column()], keyword()) :: binary()
  def xlsx(rows, columns, opts \\ []) do
    readers = Enum.map(columns, &reader/1)
    heads = Enum.map(columns, &label/1)

    {lines, {count, widths}} =
      Enum.map_reduce(rows, {1, Enum.map(heads, &(String.length(&1) + 3))}, fn row, {n, widths} ->
        if n == @most_rows,
          do: raise(ArgumentError, "an Excel sheet has room for #{@most_rows - 1} rows; use CSV")

        cells = for read <- readers, do: read.(row) |> cell()
        widths = Enum.zip_with(widths, cells, fn width, cell -> max(width, wide(cell)) end)
        {xml_row(cells, n + 1), {n + 1, widths}}
      end)

    head = xml_row(Enum.map(heads, &{:head, &1}), 1)
    sheet = sheet_name(opts[:sheet])

    files = [
      {"[Content_Types].xml", content_types()},
      {"_rels/.rels", rels([{"rId1", "officeDocument", "xl/workbook.xml"}])},
      {"xl/workbook.xml", workbook(sheet, length(columns), count)},
      {"xl/_rels/workbook.xml.rels",
       rels([{"rId1", "worksheet", "worksheets/sheet1.xml"}, {"rId2", "styles", "styles.xml"}])},
      {"xl/styles.xml", styles()},
      {"xl/worksheets/sheet1.xml", worksheet([head | lines], widths, count, opts[:rtl])}
    ]

    files = for {name, content} <- files, do: {~c"#{name}", IO.iodata_to_binary(content)}
    {:ok, {_name, binary}} = :zip.create(~c"table.xlsx", files, [:memory])
    binary
  end

  defp reader(%{value: value}) when is_function(value, 1), do: value
  defp reader(%{key: key}), do: &TableQuery.value(&1, key)

  defp label(column), do: to_string(column[:label] || column.key)

  # ---- CSV

  defp csv_cell(value, separator) do
    {text, typed?} =
      case cell(value) do
        nil -> {"", false}
        {:text, text} -> {text, true}
        {:number, text} -> {text, false}
        {:bool, value} -> {to_string(value), false}
        {_date, value} -> {iso(value), false}
      end

    text = if typed? and formula?(text), do: "'" <> text, else: text

    if String.contains?(text, [separator, "\"", "\n", "\r"]),
      do: [?", String.replace(text, "\"", "\"\""), ?"],
      else: text
  end

  defp formula?(<<first, _::binary>>) when first in ~c"=+-@\t\r", do: true
  defp formula?(_text), do: false

  defp iso(%Date{} = date), do: Date.to_iso8601(date)
  defp iso(time), do: time |> NaiveDateTime.truncate(:second) |> NaiveDateTime.to_string()

  # ---- the kind of a value

  defp cell(nil), do: nil
  defp cell(value) when is_boolean(value), do: {:bool, value}
  defp cell(value) when is_integer(value), do: {:number, Integer.to_string(value)}
  defp cell(value) when is_float(value), do: {:number, :erlang.float_to_binary(value, [:short])}
  defp cell(%Date{} = value), do: {:date, value}
  defp cell(%NaiveDateTime{} = value), do: {:time, value}
  # Excel knows no time zones: it shows the clock of the value's own zone.
  defp cell(%DateTime{} = value), do: {:time, DateTime.to_naive(value)}

  # written out here, because the package that knows this kind of number may not be there
  defp cell(%{__struct__: Decimal, sign: sign, coef: coef, exp: exp}) when is_integer(coef),
    do: {:number, if(sign < 0, do: "-", else: "") <> decimal(Integer.to_string(coef), exp)}

  defp cell(%{__struct__: Decimal}), do: nil

  defp cell(value) when is_list(value) do
    {:text, if(List.ascii_printable?(value), do: to_string(value), else: Enum.join(value, ", "))}
  end

  defp cell(value), do: {:text, to_string(value)}

  defp decimal(digits, exp) when exp >= 0, do: digits <> String.duplicate("0", exp)

  defp decimal(digits, exp) do
    {whole, part} = digits |> String.pad_leading(1 - exp, "0") |> String.split_at(exp)
    whole <> "." <> part
  end

  # ---- Excel: a zip file of XML

  defp xml_row(cells, n) do
    cells =
      for {cell, index} <- Enum.with_index(cells),
          cell != nil,
          do: xml_cell(cell, [letters(index), "#{n}"])

    ["<row r=\"#{n}\">", cells, "</row>"]
  end

  defp xml_cell({:number, text}, at), do: ["<c r=\"", at, "\"><v>", text, "</v></c>"]

  defp xml_cell({:bool, value}, at),
    do: ["<c r=\"", at, "\" t=\"b\"><v>", if(value, do: "1", else: "0"), "</v></c>"]

  defp xml_cell({:date, date}, at),
    do: ["<c r=\"", at, "\" s=\"2\"><v>", "#{Date.diff(date, ~D[1899-12-30])}", "</v></c>"]

  defp xml_cell({:time, time}, at) do
    days = NaiveDateTime.diff(time, ~N[1899-12-30 00:00:00]) / 86_400
    ["<c r=\"", at, "\" s=\"3\"><v>", :erlang.float_to_binary(days, [:short]), "</v></c>"]
  end

  defp xml_cell({kind, text}, at) do
    style = if kind == :head, do: " s=\"1\"", else: ""

    [
      ["<c r=\"", at, "\"", style, " t=\"inlineStr\"><is><t xml:space=\"preserve\">"],
      [escape(text), "</t></is></c>"]
    ]
  end

  defp letters(index) when index < 26, do: <<?A + index>>
  defp letters(index), do: letters(div(index, 26) - 1) <> <<?A + rem(index, 26)>>

  # Letters that XML cannot hold would make the whole file unreadable. One pass, since a long
  # list has a million of them.
  defp escape(text), do: escape(text, 0, <<>>)

  defp escape(<<>>, _count, done), do: done
  defp escape(_text, @most_letters, done), do: done
  defp escape(<<?&, rest::binary>>, n, done), do: escape(rest, n + 1, done <> "&amp;")
  defp escape(<<?<, rest::binary>>, n, done), do: escape(rest, n + 1, done <> "&lt;")
  defp escape(<<?>, rest::binary>>, n, done), do: escape(rest, n + 1, done <> "&gt;")
  defp escape(<<?", rest::binary>>, n, done), do: escape(rest, n + 1, done <> "&quot;")

  defp escape(<<char::utf8, rest::binary>>, n, done)
       when char >= 32 and char not in [0xFFFE, 0xFFFF],
       do: escape(rest, n + 1, <<done::binary, char::utf8>>)

  defp escape(<<char, rest::binary>>, n, done) when char in [?\t, ?\n, ?\r],
    do: escape(rest, n + 1, <<done::binary, char>>)

  defp escape(<<_, rest::binary>>, n, done), do: escape(rest, n, done)

  defp wide(nil), do: 0
  defp wide({:date, _}), do: 12
  defp wide({:time, _}), do: 18
  defp wide({:bool, _}), do: 8
  defp wide({_kind, text}) when byte_size(text) > 240, do: 60
  defp wide({_kind, text}), do: min(String.length(text) + 2, 60)

  # Excel takes no name with these letters, nor a longer one.
  defp sheet_name(name) do
    case (name || "")
         |> String.replace(~r/[\[\]:*?\/\\]/, " ")
         |> String.trim()
         |> String.trim("'") do
      "" -> "Sheet1"
      name -> String.slice(name, 0, 31)
    end
  end

  @head ~s(<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n)
  @main "http://schemas.openxmlformats.org/spreadsheetml/2006/main"
  @office "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
  @package "http://schemas.openxmlformats.org/package/2006"

  defp content_types do
    kind = "application/vnd.openxmlformats-officedocument.spreadsheetml"

    [
      [@head, ~s(<Types xmlns="#{@package}/content-types">)],
      ~s(<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>),
      ~s(<Default Extension="xml" ContentType="application/xml"/>),
      ~s(<Override PartName="/xl/workbook.xml" ContentType="#{kind}.sheet.main+xml"/>),
      ~s(<Override PartName="/xl/worksheets/sheet1.xml" ContentType="#{kind}.worksheet+xml"/>),
      ~s(<Override PartName="/xl/styles.xml" ContentType="#{kind}.styles+xml"/></Types>)
    ]
  end

  defp rels(list) do
    [
      [@head, ~s(<Relationships xmlns="#{@package}/relationships">)],
      for(
        {id, type, to} <- list,
        do: ~s(<Relationship Id="#{id}" Type="#{@office}/#{type}" Target="#{to}"/>)
      ),
      "</Relationships>"
    ]
  end

  defp workbook(sheet, columns, count) do
    range = "'#{String.replace(sheet, "'", "''")}'!$A$1:$#{letters(max(columns, 1) - 1)}$#{count}"

    [
      [@head, ~s(<workbook xmlns="#{@main}" xmlns:r="#{@office}"><sheets>)],
      [~s(<sheet name="), escape(sheet), ~s(" sheetId="1" r:id="rId1"/></sheets><definedNames>)],
      ~s(<definedName name="_xlnm._FilterDatabase" localSheetId="0" hidden="1">),
      [escape(range), "</definedName></definedNames></workbook>"]
    ]
  end

  # The styles by number: 0 plain, 1 a heading, 2 a date, 3 a date with its time.
  defp styles do
    [
      [@head, ~s(<styleSheet xmlns="#{@main}"><numFmts count="2">)],
      ~s(<numFmt numFmtId="164" formatCode="yyyy\\-mm\\-dd"/>),
      ~s(<numFmt numFmtId="165" formatCode="yyyy\\-mm\\-dd\\ hh:mm"/></numFmts>),
      ~s(<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>),
      ~s(<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>),
      ~s(<fills count="2"><fill><patternFill patternType="none"/></fill>),
      ~s(<fill><patternFill patternType="gray125"/></fill></fills>),
      ~s(<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>),
      ~s(<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>),
      ~s(<cellXfs count="4"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>),
      ~s(<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>),
      ~s(<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>),
      ~s(<xf numFmtId="165" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>),
      ~s(</cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>),
      ~s(</styleSheet>)
    ]
  end

  defp worksheet(lines, widths, count, rtl) do
    range = "A1:#{letters(max(length(widths), 1) - 1)}#{count}"
    rtl = if rtl, do: ~s( rightToLeft="1"), else: ""

    cols =
      for {width, n} <- Enum.with_index(widths, 1),
          do: ~s(<col min="#{n}" max="#{n}" width="#{width}" customWidth="1"/>)

    [
      [@head, ~s(<worksheet xmlns="#{@main}"><dimension ref="#{range}"/>)],
      ~s(<sheetViews><sheetView#{rtl} workbookViewId="0">),
      ~s(<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>),
      ~s(</sheetView></sheetViews>),
      if(cols != [], do: ["<cols>", cols, "</cols>"], else: []),
      ["<sheetData>", lines, "</sheetData>"],
      ~s(<autoFilter ref="#{range}"/></worksheet>)
    ]
  end
end
