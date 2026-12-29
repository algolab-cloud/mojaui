defmodule MojaUIDocs.Components.FileTypeTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.FileType

  defp icon(attrs), do: render_component(&FileType.file_type/1, attrs)

  test "the extension tells the family, in any letters" do
    for {name, family} <- [
          {"lease.pdf", "pdf"},
          {"a/b.c/LEASE.PDF", "pdf"},
          {"photos.tar.gz", "archive"},
          {"rent.xlsx", "sheet"},
          {"logo.svg", "drawing"},
          {"Dockerfile", "code"},
          {".gitignore", "code"},
          {"contracts/", "folder"},
          {"backup.q3x", "unknown"},
          {"Mr. Smith writes", "unknown"},
          {"", "unknown"},
          {nil, "unknown"}
        ] do
      assert FileType.family(name) == family, inspect(name)
    end
  end

  test "the MIME type helps a name that says nothing, and only then" do
    for {type, family} <- [
          {"image/png", "image"},
          {"image/svg+xml", "drawing"},
          {"text/csv; charset=utf-8", "sheet"},
          {"text/plain", "text"},
          {"application/vnd.openxmlformats-officedocument.wordprocessingml.document", "document"},
          {"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", "sheet"},
          {"application/vnd.ms-powerpoint", "slides"},
          {"application/epub+zip", "book"},
          {"application/json", "data"},
          {"application/octet-stream", "unknown"}
        ] do
      assert FileType.family("scan", type) == family, type
    end

    assert FileType.family("lease.pdf", "image/png") == "pdf"
  end

  test "every family has a drawing, a colour and a name in every variant" do
    names = ~w(pdf document text sheet slides image drawing video audio archive code data font
               book mail calendar app key folder unknown)

    for family <- names, variant <- ~w(page tile solid label plain) do
      html = icon(family: family, variant: variant)
      assert attr_of(html, "[data-slot=file-type]", "data-family") == family
      assert Enum.any?(classes(html, "[data-slot=file-type]"), &String.starts_with?(&1, "text-"))
    end

    with_locale("sw", fn ->
      words = Enum.map(names, &FileType.family_name/1)
      assert length(Enum.uniq(words)) == length(names)
    end)
  end

  test "the extension is written when there is room for it" do
    assert icon(name: "lease.pdf", size: "lg") =~ ~r">\s*PDF\s*</text>"
    refute icon(name: "lease.pdf") =~ "PDF"
    assert icon(name: "lease.pdf", extension: true) =~ ~r">\s*PDF\s*</text>"
    refute icon(name: "lease.pdf", size: "lg", extension: false) =~ "PDF"
    refute icon(name: "app.properties", size: "lg") =~ "<text"
    assert icon(name: "backup.q3x", size: "lg") =~ ~r">\s*Q3X\s*</text>"
    assert icon(name: "rent.xlsx", variant: "label") =~ "XLSX"
    # With no extension the square has the drawing.
    assert icon(type: "image/png", variant: "label") =~ "<path"
  end

  test "it is silent, unless it has a label" do
    assert attr_of(icon(name: "a.pdf"), "svg", "aria-hidden") == "true"
    html = icon(name: "a.pdf", label: "Lease")
    assert attr_of(html, "svg", "role") == "img"
    assert attr_of(html, "svg", "aria-label") == "Lease"
    assert attr_of(html, "svg", "aria-hidden") == nil
  end

  test "sizes, tones and the caller's class" do
    assert "h-20" in classes(icon(name: "a.pdf", size: "xl"), "svg")
    assert "size-16" in classes(icon(name: "a.pdf", size: "xl", variant: "tile"), "span")
    assert "text-destructive" in classes(icon(name: "a.pdf"), "svg")
    assert "text-muted-foreground" in classes(icon(name: "a.pdf", tone: "neutral"), "svg")
    refute "text-destructive" in classes(icon(name: "a.pdf", tone: "current"), "svg")
    html = icon(name: "a.pdf", class: "h-9")
    assert "h-9" in classes(html, "svg")
    refute "h-10" in classes(html, "svg")
  end

  test "the names, in English and in Kiswahili" do
    with_locale("en", fn -> assert FileType.family_name("sheet") == "Spreadsheet" end)
    with_locale("sw", fn -> assert FileType.family_name("sheet") == "Lahajedwali" end)
  end
end
