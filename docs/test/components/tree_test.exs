defmodule MojaUIDocs.Components.TreeTest do
  use MojaUIDocs.ComponentCase, async: true
  import MojaUI.Components.Tree

  @items [
    %{
      value: "a",
      label: "Alpha",
      children: [%{"value" => "a/1", "label" => "One"}, %{value: :two, label: "Two"}]
    },
    %{value: "b", label: "Beta", lazy: true},
    %{value: "c", label: "Gamma", disabled: true, patch: "?c"}
  ]

  defp render_tree(attrs) do
    assigns = %{attrs: Map.merge(%{id: "t", label: "Things", items: @items}, Map.new(attrs))}
    rendered_to_string(~H"<.tree {@attrs} />")
  end

  defp values(html, selector),
    do:
      html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) |> LazyHTML.attribute("value")

  test "one choice: the element, its parts and the input of a named tree" do
    html = render_tree(value: "a/1", name: "pick", open: ["a"], on_change: "pick")

    assert attr_of(html, "ui-tree", "mode") == "single"
    assert attr_of(html, "ui-tree", "default-value") == "a/1"
    assert attr_of(html, "ui-tree", "aria-label") == "Things"
    refute attr_of(html, "ui-tree", "checkable")
    assert attr_of(html, "#t", "data-moja-value") == "a/1"
    assert attr_of(html, "#t", "data-moja-on-change") =~ "pick"
    assert values(html, "ui-tree-item") == ["a", "a/1", "two", "b", "c"]
    assert attr_of(html, "ui-tree-item[value=b]", "branch") == ""
    assert attr_of(html, "ui-tree-item[value=c]", "disabled") == ""
    refute attr_of(html, "ui-tree-group", "hidden")
    assert values(html, ~s(input[name=pick])) == ["a/1"]
    assert attr_of(html, "#t-state", "data-open") == ~s(["a"])
    assert attr_of(html, "#t-state", "phx-hook") == "MojaUI.Components.Tree.Tree"
  end

  test "a closed branch is hidden" do
    assert attr_of(render_tree([]), "ui-tree-group", "hidden") == ""
  end

  test "several choices: checkboxes, a list value and name[]" do
    html = render_tree(choice: "multiple", value: ["a/1", :two], name: "pick")
    assert attr_of(html, "ui-tree", "checkable") == ""
    assert attr_of(html, "ui-tree", "mode") == "none"
    assert values(html, ~s(input[name="pick[]"])) == ["a/1", "two"]
    assert "border-muted-foreground" in classes(html, "ui-tree-item-checkbox")

    empty = render_tree(choice: "multiple", name: "pick[]")
    assert values(empty, ~s(input[name="pick[]"])) == [""]
  end

  test "links: the current page, and no inputs" do
    html = render_tree(choice: "none", value: "c", name: "x")
    assert attr_of(html, "ui-tree", "current") == "c"
    assert attr_of(html, "ui-tree-item-label[as-child] a", "href") == "?c"
    refute html =~ "<input"
  end

  test "a form field gives the id, the name, the value and the invalid state" do
    form =
      Phoenix.Component.to_form(%{"areas" => ["a/1"]},
        as: "role",
        errors: [areas: {"bad", []}]
      )

    assigns = %{form: form, items: @items}

    html =
      rendered_to_string(~H"""
      <.tree field={@form[:areas]} label="Areas" choice="multiple" items={@items} />
      """)

    assert attr_of(html, "ui-tree", "id") == "role_areas-tree"
    assert values(html, ~s(input[name="role[areas][]"])) == ["a/1"]
    assert attr_of(html, "#role_areas-state", "data-invalid") == "true"
  end

  test "a failed branch and an empty tree, in English and Kiswahili" do
    failed = [%{value: "x", label: "X", lazy: true, failed: 2}]

    with_locale("en", fn ->
      assert attr_of(render_tree(items: failed), "template", "data-tree-failed") == "2"
      assert render_tree(items: []) =~ "Nothing here."
      assert attr_of(render_tree([]), "#t-state", "data-text") =~ "Loading {label}"
    end)

    with_locale("sw", fn ->
      assert render_tree(items: []) =~ "Hakuna kitu hapa."
      assert attr_of(render_tree([]), "#t-state", "data-text") =~ "Inapakia {label}"
    end)
  end

  test "no label, no id or an unknown choice raises" do
    assert_raise ArgumentError, ~r/label/, fn -> render_tree(label: nil) end
    assert_raise ArgumentError, ~r/`id`/, fn -> render_tree(id: nil) end
    assert_raise ArgumentError, ~r/choice/, fn -> render_tree(choice: "many") end
  end

  test "guides, low rows and movement reach every level, and are off by default" do
    items = [
      %{
        value: "a",
        label: "A",
        children: [%{value: "b", label: "B", children: [%{value: "c", label: "C"}]}]
      }
    ]

    all = fn html, selector ->
      html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) |> LazyHTML.attribute("class")
    end

    plain = render_tree(items: items)
    assert all.(plain, "ui-tree-group") == ["block ps-5", "block ps-5"]

    html = render_tree(items: items, guides: true, size: "sm", animate: true)
    assert [_, _] = groups = all.(html, "ui-tree-group")

    for group <- groups do
      assert group =~ "border-s"
      # the items stay where they were: 1rem, the line and what is left of 1.25rem
      assert group =~ "ms-4"
      assert group =~ "starting:opacity-0"
      refute group =~ "ps-5"
    end

    for row <- all.(html, "ui-tree-item-label"), do: assert(row =~ "h-7")
    assert_raise ArgumentError, ~r/"tiny"/, fn -> render_tree(size: "tiny") end
  end
end
