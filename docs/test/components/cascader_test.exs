defmodule MojaUIDocs.Components.CascaderTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Cascader

  @places [
    {"Dar", "dar", [{"Ilala", "ilala", [{"Upanga", "upanga"}]}, {"Temeke", :temeke}]},
    %{label: "Mwanza", value: 7, children: [%{label: "Pamba", value: "pamba", disabled: true}]},
    "Zanzibar"
  ]

  defp cascader(attrs) do
    attrs = Keyword.merge([id: "c", options: @places, label: "Ward"], attrs)
    render_component(&Cascader.cascader/1, attrs)
  end

  defp shown(html),
    do: html |> LazyHTML.from_fragment() |> LazyHTML.query("#c-text") |> LazyHTML.text()

  test "path gives the way to a value, or nothing" do
    assert Cascader.path(@places, "upanga") ==
             [{"Dar", "dar"}, {"Ilala", "ilala"}, {"Upanga", "upanga"}]

    assert Cascader.path(@places, :temeke) == [{"Dar", "dar"}, {"Temeke", "temeke"}]
    assert Cascader.path(@places, 7) == [{"Mwanza", "7"}]
    assert Cascader.path(@places, "Zanzibar") == [{"Zanzibar", "Zanzibar"}]
    for none <- [nil, "", "nowhere"], do: assert(Cascader.path(@places, none) == [])
  end

  test "the button says the way, or only the option" do
    assert shown(cascader(value: "upanga")) == "Dar / Ilala / Upanga"
    assert shown(cascader(value: "upanga", show: "last")) == "Upanga"
    assert attr_of(cascader(value: "upanga"), "#c-text", "data-empty") == nil
  end

  test "a value that is not in the tree is no value" do
    html = cascader(value: "nowhere", name: "ward")
    assert attr_of(html, "#c", "value") == ""
    assert attr_of(html, "#c", "name") == "ward"
    assert attr_of(html, "#c-text", "data-empty") == ""
  end

  test "the tree goes to the browser in one shape" do
    assert [dar, mwanza, zanzibar] =
             cascader([]) |> attr_of("#c-cascader", "data-tree") |> JSON.decode!()

    assert %{"value" => "dar", "children" => [%{"value" => "ilala"}, %{"value" => "temeke"}]} =
             dar

    assert %{"value" => "7", "children" => [%{"disabled" => true}]} = mwanza

    assert zanzibar == %{
             "label" => "Zanzibar",
             "value" => "Zanzibar",
             "children" => [],
             "disabled" => false
           }
  end

  test "two equal values are told to the developer" do
    assert_raise ArgumentError, ~r/"a" stands more than once/, fn ->
      cascader(options: [{"A", "a"}, {"B", "b", [{"A", "a"}]}])
    end

    assert_raise ArgumentError, ~r/needs a `label`/, fn -> cascader(label: nil) end
    assert_raise ArgumentError, ~r/needs an `id`/, fn -> cascader(id: nil) end
  end

  test "a form field gives the name, the value and the error" do
    form = to_form(%{"ward" => "upanga"}, as: "a", errors: [ward: {"can't be blank", []}])
    html = cascader(id: nil, field: form[:ward], label: nil, "aria-describedby": nil)
    assert attr_of(html, "#a_ward", "name") == "a[ward]"
    assert attr_of(html, "#a_ward", "value") == "upanga"
    assert attr_of(html, "#a_ward-cascader", "aria-invalid") == "true"

    assert attr_of(html, "#a_ward-popover-trigger-button", "aria-labelledby") ==
             "a_ward-label a_ward-text"
  end

  test "the options" do
    refute attr_of(cascader(searchable: false), "[data-search]", "id")
    refute attr_of(cascader([]), "[data-clear]", "type")
    assert attr_of(cascader(clearable: true), "[data-clear]", "hidden") == ""
    assert attr_of(cascader(clearable: true, value: "upanga"), "[data-clear]", "hidden") == nil
    assert attr_of(cascader(disabled: true), "fieldset", "disabled") == ""
    assert attr_of(cascader(disabled: true), "#c", "disabled") == ""
    assert "h-8" in classes(cascader(size: "sm"), "#c-popover-trigger-button")
    assert "mt-2" in classes(cascader(class: "mt-2"), "#c-popover-trigger-button")
  end

  test "the words, in English and in Kiswahili" do
    with_locale("en", fn ->
      assert shown(cascader([])) == "Select an option"
      assert attr_of(cascader([]), "[data-search]", "aria-label") == "Search all levels"
    end)

    with_locale("sw", fn ->
      assert shown(cascader([])) == "Chagua chaguo"
      assert attr_of(cascader([]), "[data-search]", "aria-label") == "Tafuta ngazi zote"
    end)
  end
end
