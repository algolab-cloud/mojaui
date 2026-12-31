defmodule MojaUI.TableExportTest do
  use ExUnit.Case, async: true

  alias MojaUI.{TableExport, TableQuery}

  defp columns do
    [
      %{key: "name", label: "Name"},
      %{key: "stock", label: "In stock"},
      %{key: "town", label: "Town", value: & &1.place.town}
    ]
  end

  @rows [
    %{id: 1, name: "Maize", stock: 12, place: %{town: "Iringa"}},
    %{id: 2, name: "Beans", stock: 3, place: %{town: "Mbeya"}},
    %{id: 3, name: "Rice", stock: 40, place: %{town: "Iringa"}}
  ]

  defp csv(rows, columns, opts \\ []),
    do: rows |> TableExport.csv(columns, opts) |> IO.iodata_to_binary()

  defp cells(values), do: csv([%{v: values}], [%{key: "v"}]) |> String.split("\r\n") |> Enum.at(1)

  defp files(binary) do
    {:ok, files} = :zip.unzip(binary, [:memory])
    Map.new(files, fn {name, content} -> {to_string(name), content} end)
  end

  defp sheet(rows, columns, opts \\ []),
    do: files(TableExport.xlsx(rows, columns, opts))["xl/worksheets/sheet1.xml"]

  describe "rows/5 and columns/2" do
    test "gives the filtered rows in the order of the table" do
      query = TableQuery.new(sort_by: "stock", sort_dir: "desc")
      query = %{query | filters: %{"name" => {"has", "e"}}}

      assert [%{name: "Rice"}, %{name: "Maize"}, %{name: "Beans"}] =
               TableExport.rows(@rows, query, %{})

      query = %{query | filters: %{"name" => {"has", "ri"}}}
      assert [%{name: "Rice"}] = TableExport.rows(@rows, query, %{"rows" => "all"})
    end

    test "sorts by the value of a column" do
      query = TableQuery.new(sort_by: "town", sort_dir: "desc")
      assert [%{id: 2} | _] = TableExport.rows(@rows, query, %{}, columns())
    end

    test "gives the selected rows, by the row's key" do
      query = TableQuery.new(selected: [3, 1])
      params = %{"rows" => "selected"}
      assert [%{id: 1}, %{id: 3}] = TableExport.rows(@rows, query, params)

      query = TableQuery.new(selected: ["Beans"])
      assert [%{id: 2}] = TableExport.rows(@rows, query, params, [], row_key: & &1.name)
    end

    test "gives the columns as a person arranged them" do
      assert TableExport.columns(columns(), TableQuery.new()) == columns()

      query = TableQuery.new(columns: "town,-stock,name")
      assert ["town", "name"] = Enum.map(TableExport.columns(columns(), query), & &1.key)
    end
  end

  describe "csv/3" do
    test "writes the headings and the rows, for Excel to read" do
      assert csv(@rows, columns()) ==
               "\uFEFFName,In stock,Town\r\nMaize,12,Iringa\r\nBeans,3,Mbeya\r\nRice,40,Iringa\r\n"

      assert csv([], columns()) == "\uFEFFName,In stock,Town\r\n"
    end

    test "quotes what would break a line" do
      assert cells("a,b") == ~s("a,b")
      assert cells(~s(5" pipe)) == ~s("5"" pipe")
      assert csv([%{v: "a\nb"}], [%{key: "v"}]) =~ ~s("a\nb"\r\n)
      assert csv([%{v: "a;b"}], [%{key: "v"}], separator: ";") =~ ~s("a;b")
      assert cells("a;b") == "a;b"
    end

    test "a text that is a formula stays a text, and a number a number" do
      assert cells("=1+1") == "'=1+1"
      assert cells("@SUM(A1)") == "'@SUM(A1)"
      assert cells(~s|=HYPERLINK("x","y")|) == ~s|"'=HYPERLINK(""x"",""y"")"|
      assert cells("+255 700") == "'+255 700"
      assert cells(-5) == "-5"
      assert cells(-1.5) == "-1.5"
    end

    test "writes each kind of value" do
      assert cells(nil) == ""
      assert cells(true) == "true"
      assert cells(~D[2027-03-01]) == "2027-03-01"
      assert cells(~N[2027-03-01 08:30:00.123456]) == "2027-03-01 08:30:00"
      assert cells(:waiting) == "waiting"
      assert cells(["a", "b"]) == ~s("a, b")
    end

    test "writes a Decimal as a number" do
      decimal = fn sign, coef, exp -> %{__struct__: Decimal, sign: sign, coef: coef, exp: exp} end
      assert cells(decimal.(1, 12_550, -2)) == "125.50"
      assert cells(decimal.(-1, 5, -3)) == "-0.005"
      assert cells(decimal.(1, 12, 3)) == "12000"
      assert cells(decimal.(1, 0, 0)) == "0"
      assert cells(decimal.(1, :NaN, 0)) == ""
    end

    test "a stream takes its rows as they are asked for" do
      parts = 1..1_000_000_000 |> Stream.map(&%{n: &1}) |> TableExport.csv_stream([%{key: "n"}])
      assert parts |> Enum.take(3) |> IO.iodata_to_binary() == "\uFEFFn\r\n1\r\n2\r\n"
    end
  end

  # not on the path of a test by itself
  setup_all do
    Mix.ensure_application!(:xmerl)
    :ok
  end

  describe "xlsx/3" do
    test "every part is XML that can be read" do
      for {name, content} <- files(TableExport.xlsx(@rows, columns(), sheet: "A & B's")) do
        assert {{:xmlElement, _, _, _, _, _, _, _, _, _, _, _}, []} =
                 content |> :binary.bin_to_list() |> :xmerl_scan.string(quiet: true),
               name
      end
    end

    test "a value keeps its kind" do
      columns = for key <- ~w(text whole part yes day time none)a, do: %{key: "#{key}"}

      row = %{
        text: "=1+1 <b> & é",
        whole: 12,
        part: 1.5,
        yes: true,
        day: ~D[2027-03-01],
        time: ~N[2027-03-01 12:00:00],
        none: nil
      }

      xml = sheet([row], columns)

      assert xml =~
               ~s(<c r="A2" t="inlineStr"><is><t xml:space="preserve">=1+1 &lt;b&gt; &amp; é</t>)

      assert xml =~ ~s(<c r="B2"><v>12</v>)
      assert xml =~ ~s(<c r="C2"><v>1.5</v>)
      assert xml =~ ~s(<c r="D2" t="b"><v>1</v>)
      # 2027-03-01 is day 46447 of a spreadsheet
      assert xml =~ ~s(<c r="E2" s="2"><v>46447</v>)
      assert xml =~ ~s(<c r="F2" s="3"><v>46447.5</v>)
      refute xml =~ ~s(r="G2")
    end

    test "names the columns after Z, and holds the headings" do
      columns = for n <- 1..28, do: %{key: "k#{n}"}
      xml = sheet([Map.new(columns, &{&1.key, 1})], columns)
      assert xml =~ ~s(<c r="Z2">)
      assert xml =~ ~s(<c r="AA2">)
      assert xml =~ ~s(<c r="AB2">)
      assert xml =~ ~s(<autoFilter ref="A1:AB2"/>)
      assert xml =~ ~s(state="frozen")
    end

    test "leaves out letters that XML cannot hold" do
      xml = sheet([%{v: <<"a", 0, 7, "b", 255, "c">>}], [%{key: "v"}])
      assert xml =~ ">abc</t>"
    end

    test "a sheet from right to left, with a name that Excel takes" do
      assert sheet(@rows, columns(), rtl: true) =~ ~s(rightToLeft="1")

      book =
        files(
          TableExport.xlsx(@rows, columns(), sheet: "Stock [a/b]: " <> String.duplicate("x", 40))
        )

      [_, name] = Regex.run(~r/<sheet name="([^"]*)"/, book["xl/workbook.xml"])
      assert name =~ "Stock  a b"
      assert String.length(name) == 31
    end
  end

  describe "push/5" do
    defp pushed(params, opts \\ []) do
      socket = TableExport.push(%Phoenix.LiveView.Socket{}, params, @rows, columns(), opts)
      assert [[event, payload]] = socket.private.live_temp.push_events
      {event, payload}
    end

    test "gives the file to the table that asked" do
      {event, payload} = pushed(%{"table" => "goods", "format" => "csv"}, name: "stock")
      assert event == "moja:table-export"
      assert %{table: "goods", name: "stock.csv", rows: 3, type: "text/csv" <> _} = payload
      assert Base.decode64!(payload.data) == csv(@rows, columns())
    end

    test "is an Excel file when nothing else is asked" do
      {_event, payload} = pushed(%{"table" => "goods", "format" => "exe"})
      assert payload.name == "table.xlsx"
      assert "PK" <> _ = Base.decode64!(payload.data)
    end
  end
end
