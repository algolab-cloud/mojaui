defmodule MojaUIDocs.Components.TagsInputTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.TagsInput

  defp tags(extra) do
    assigns = %{extra: Map.new(extra)}

    rendered_to_string(~H"""
    <TagsInput.tags_input id="t" {@extra} />
    """)
  end

  defp values(html) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("#t-values input")
    |> LazyHTML.attribute("value")
  end

  test "needs an id or a field" do
    assigns = %{}

    assert_raise ArgumentError, ~r/needs an `id`/, fn ->
      rendered_to_string(~H"""
      <TagsInput.tags_input name="tags" />
      """)
    end
  end

  test "sends an ordinary list, and one empty string when there is nothing" do
    html = tags(name: "tags", value: ["a", "b"])

    assert values(html) == ["a", "b"]
    assert attr_of(tags(name: "tags"), "#t-values input", "name") == "tags[]"
    assert values(tags(name: "tags", value: [])) == [""]
    assert values(tags(name: "tags", value: [""])) == [""]
    assert values(tags(value: ["a"])) == []
  end

  test "the text field has no name of its own" do
    html = tags(name: "tags")

    assert attr_of(html, "input[data-tags-field]", "name") == nil
    assert attr_of(html, "input[data-tags-field]", "id") == "t"
  end

  test "each tag has a named remove button, in both languages" do
    en = with_locale("en", fn -> tags(value: ["Water"]) end)
    sw = with_locale("sw", fn -> tags(value: ["Maji"]) end)

    assert attr_of(en, "ul button", "aria-label") == "Remove Water"
    assert attr_of(sw, "ul button", "aria-label") == "Ondoa Maji"
  end

  test "the texts for the browser hold a place for the tag and the limit" do
    html = with_locale("en", fn -> tags(max: 3) end)

    assert attr_of(html, "#t-root", "data-added") == "__tag__ added"
    assert attr_of(html, "#t-root", "data-duplicate") == "__tag__ is already added"
    assert attr_of(html, "#t-root", "data-full") == "No more than 3 tags"

    assert with_locale("sw", fn -> attr_of(tags(max: 1), "#t-root", "data-full") end) ==
             "Mwisho ni lebo 1"

    assert attr_of(tags([]), "#t-root", "data-full") == nil
  end

  test "is the box of an input, and uses no pill" do
    html = tags(value: ["a"])
    box = classes(html, ~s([data-slot="tags-input-box"]))

    assert "rounded-md" in box
    assert "min-h-9" in box
    refute "rounded-full" in classes(html, "li")
  end

  test "suggestions are buttons named for what they add" do
    html = with_locale("en", fn -> tags(suggestions: ["Rice"]) end)

    assert attr_of(html, "[data-suggestion]", "aria-label") == "Add Rice"
    assert attr_of(html, ~s([data-slot="tags-input-suggestions"]), "aria-label") == "Suggestions"
    refute tags([]) =~ "tags-input-suggestions"
  end

  test "on_search is encoded with its target, and a wrong one raises" do
    assert attr_of(tags(on_search: "find"), "#t-root", "data-on-search") =~ "find"

    assert_raise ArgumentError, ~r/on_search/, fn -> tags(on_search: 1) end
  end

  test "disabled reaches the field, the buttons and the hidden inputs" do
    html = tags(name: "tags", value: ["a"], disabled: true)

    assert attr_of(html, "input[data-tags-field]", "disabled") == ""
    assert attr_of(html, "ul button", "disabled") == ""
    assert attr_of(html, "#t-values input", "disabled") == ""
  end

  test "with a field: names, and aria-invalid once used" do
    assigns = %{
      form: to_form(%{"tags" => ["a"]}, as: "post", errors: [tags: {"is bad", []}])
    }

    html =
      rendered_to_string(~H"""
      <TagsInput.tags_input field={@form[:tags]} />
      """)

    assert attr_of(html, "#post_tags-values input", "name") == "post[tags][]"
    assert attr_of(html, "input[data-tags-field]", "aria-invalid") == "true"
  end

  test "the limit example names a day in the page's language" do
    alias MojaUI.Examples.TagsInput.Limit

    en = with_locale("en", fn -> render_component(Limit, id: "example") end)
    sw = with_locale("sw", fn -> render_component(Limit, id: "example") end)

    assert attr_of(en, "#example-days", "placeholder") == "Such as Monday"
    assert attr_of(sw, "#example-days", "placeholder") == "Kama Jumatatu"
  end

  test "the examples render" do
    alias MojaUI.Examples.TagsInput.{Basic, Form, Limit, ServerValue, Suggestions}

    with_locale("sw", fn ->
      assert render_component(Basic, id: "example") =~ "Maji"
      assert render_component(Form, id: "example") =~ "Mada"
      assert render_component(Limit, id: "example") =~ "Siku za soko"
      assert render_component(ServerValue, id: "example") =~ "Weka A na B"
      assert render_component(Suggestions, id: "example") =~ "Ongeza Mahindi"
    end)
  end

  test "the looks and heights of an input" do
    box = ~s([data-slot="tags-input-box"])

    assert "bg-muted" in classes(tags(variant: "filled"), box)
    assert "border-x-0" in classes(tags(variant: "underline"), box)
    assert "min-h-10" in classes(tags(size: "lg"), box)
    assert tags([]) == tags(variant: "outline", size: "default")
    assert "py-1" in classes(tags([]), box)
    refute "content-start" in classes(tags([]), box)

    # Where tags move, a second row must not push the first.
    for extra <- [[size: "sm"], [size: "lg"], [animate: true]] do
      assert "content-start" in classes(tags(extra), box)
    end

    assert "py-1.25" in classes(tags(animate: true), box)
    refute "py-1" in classes(tags(animate: true), box)
  end

  test "movement only when asked, with its length on the tags the browser draws" do
    assert attr_of(tags([]), ~s([data-slot="tags-input"]), "data-animate") == nil
    refute tags([]) =~ "duration-(--motion-base)"

    html = tags(animate: true)
    assert attr_of(html, ~s([data-slot="tags-input"]), "data-animate") == ""
    assert html =~ ~r/<template.*duration-\(--motion-base\).*<\/template>/s
  end
end
