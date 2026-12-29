defmodule MojaUIDocs.Components.SelectTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Select

  @fruits [{"Apple", "apple"}, {"Banana", "banana"}, {"Mango", "mango"}]

  defp render_select(assigns) do
    rendered_to_string(~H"""
    <.select id="fruit" name="fruit" options={@options} {@attrs} />
    """)
  end

  defp select_html(attrs \\ [], options \\ @fruits) do
    render_select(%{options: options, attrs: Map.new(attrs)})
  end

  describe "markup" do
    test "the select keeps the caller's id; the wrapper's id is derived from it" do
      html = select_html()

      assert attr_of(html, "ui-select", "id") == "fruit"
      root_id = attr_of(html, "[data-moja-root]", "id")
      assert root_id =~ ~r/^fruit-[0-9a-z]+$/
      # The logical id, which the runtime sends with on_change, has no hash.
      assert attr_of(html, "[data-moja-root]", "data-moja-id") == "fruit"
      assert attr_of(html, "#fruit-trigger", "type") == "button"
      assert attr_of(html, "ui-select-content", "id") == "fruit-content"
    end

    test "the wrapper is ignored by patches and marked as a moja root" do
      html = select_html()
      assert attr_of(html, "[data-moja-root]", "phx-update") == "ignore"
      assert attr_of(html, "[data-moja-root]", "data-moja-root") == "ignore"
      assert attr_of(html, "ui-select", "data-moja-el") == ""
    end

    test "data-moja-value and default-value carry the server's value" do
      html = select_html(value: "banana")
      assert attr_of(html, "[data-moja-root]", "data-moja-value") == "banana"
      assert attr_of(html, "ui-select", "default-value") == "banana"
      # the trigger shows the chosen label before UI SDK upgrades
      assert html =~ ~r{<ui-select-value[^>]*></ui-select-value>\s*<span[^>]*>\s*Banana\s*</span>}

      html = select_html(value: :mango)
      assert attr_of(html, "[data-moja-root]", "data-moja-value") == "mango"

      html = select_html()
      assert attr_of(html, "[data-moja-root]", "data-moja-value") == ""
      assert attr_of(html, "#fruit-trigger", "data-placeholder") == ""
    end

    test "options from tuples, a keyword list and atoms render the same items" do
      tuples = select_html([], [{"apple", "apple"}, {"banana", "banana"}])
      keyword = select_html([], apple: "apple", banana: "banana")
      atoms = select_html([], [:apple, :banana])
      strings = select_html([], ["apple", "banana"])

      items = fn html -> Regex.scan(~r/<ui-select-item[\s>][^>]*>/, html) end
      assert length(items.(tuples)) == 2
      assert items.(tuples) == items.(keyword)
      assert items.(tuples) == items.(atoms)
      assert items.(tuples) == items.(strings)
      assert attr_of(atoms, "ui-select-item", "value") == "apple"
    end

    test "options as keyword lists with :key, :value and :disabled, and groups" do
      html =
        select_html([], [
          {"Fruits",
           [[key: "Apple", value: "apple"], [key: "Kiwi", value: "kiwi", disabled: true]]},
          {"Vegetables", [{"Carrot", "carrot"}]}
        ])

      assert [_, _] = Regex.scan(~r/<ui-select-group[\s>]/, html)
      assert html =~ ~r{<ui-select-group-label[^>]*>\s*Fruits\s*</ui-select-group-label>}
      assert attr_of(html, ~s(ui-select-item[value="kiwi"]), "disabled") == ""
      assert attr_of(html, ~s(ui-select-item[value="apple"]), "disabled") == nil
    end

    test "a new options list gives the wrapper a new id; a new value does not" do
      a = attr_of(select_html(), "[data-moja-root]", "id")
      b = attr_of(select_html([], [{"Apple", "apple"}]), "[data-moja-root]", "id")
      c = attr_of(select_html(value: "apple"), "[data-moja-root]", "id")
      refute a == b
      assert a == c

      assert attr_of(select_html([], [{"Apple", "apple"}]), "[data-moja-root]", "data-moja-id") ==
               "fruit"
    end

    test "an option with an empty value shows its label and is the value" do
      options = [{"All", ""} | @fruits]

      for value <- [nil, ""] do
        html = select_html([value: value], options)
        assert attr_of(html, "ui-select", "default-value") == ""
        assert attr_of(html, "#fruit-trigger", "data-placeholder") == nil
        assert html =~ ~r{<span[^>]*>\s*All\s*</span>}
      end

      # Without one, no value means the placeholder.
      assert attr_of(select_html(value: ""), "ui-select", "default-value") == nil
      assert attr_of(select_html(value: ""), "#fruit-trigger", "data-placeholder") == ""
    end

    test "an error or a description keeps the wrapper's id, so the select stays mounted" do
      plain = select_html()
      html = select_html("aria-invalid": "true", "aria-describedby": "fruit-error")

      assert attr_of(html, "[data-moja-root]", "id") == attr_of(plain, "[data-moja-root]", "id")
      assert attr_of(html, "[data-moja-root]", "data-moja-invalid") == "true"
      assert attr_of(html, "[data-moja-root]", "data-moja-describedby") == "fruit-error"
      assert attr_of(html, "#fruit-trigger", "aria-invalid") == "true"
      assert attr_of(html, "#fruit-trigger", "aria-describedby") == "fruit-error"
      assert attr_of(plain, "[data-moja-root]", "data-moja-invalid") == "false"
      assert attr_of(plain, "#fruit-trigger", "aria-invalid") == nil
    end

    test "trigger classes: the input's box, h-9 by default and h-8 with size sm" do
      trigger = classes(select_html(), "#fruit-trigger")

      for class <-
            ~w(h-9 w-full rounded-md border border-input bg-transparent px-3 py-1 text-sm shadow-xs dark:bg-input/30) do
        assert class in trigger, "#{class} missing from #{inspect(trigger)}"
      end

      refute "outline-none" in trigger
      refute Enum.any?(trigger, &String.contains?(&1, "ring-ring/50"))

      small = classes(select_html(size: "sm"), "#fruit-trigger")
      assert "h-8" in small
      refute "h-9" in small
      assert attr_of(select_html(size: "sm"), "#fruit-trigger", "data-size") == "sm"
    end

    test "the caller's class is merged into the trigger and wins" do
      trigger = classes(select_html(class: "w-[180px] h-10"), "#fruit-trigger")
      assert "w-[180px]" in trigger
      assert "h-10" in trigger
      refute "w-full" in trigger
      refute "h-9" in trigger
    end

    test "the list: as wide as the trigger, 4 px below it, start-aligned, shadcn's box" do
      html = select_html()
      assert attr_of(html, "ui-select-content", "side") == "bottom"
      assert attr_of(html, "ui-select-content", "align") == "start"
      assert attr_of(html, "ui-select-content", "side-offset") == "4"
      assert attr_of(html, "ui-select-content", "hidden") == ""

      content = classes(html, "ui-select-content")

      for class <-
            ~w[min-w-(--anchor-width) rounded-md border bg-popover text-popover-foreground shadow-md p-1] do
        assert class in content, "#{class} missing from #{inspect(content)}"
      end

      refute "min-w-[8rem]" in content
    end

    test "items: rounded-sm, logical padding, a Lucide check at the end" do
      html = select_html()
      item = classes(html, "ui-select-item")

      for class <- ~w(rounded-sm ps-2 pe-8 py-1.5 text-sm) do
        assert class in item
      end

      refute "pl-2" in item
      refute "pr-8" in item
      assert "end-2" in classes(html, "ui-select-item-indicator")
      assert html =~ ~r{<ui-select-item-indicator[^>]*>\s*<svg[^>]*class="shrink-0 size-4"}
    end

    test "the trigger draws Lucide chevron-down at size-4 opacity-50" do
      html = select_html()
      [svg] = Regex.run(~r{<button[^>]*id="fruit-trigger".*?</button>}s, html)
      assert svg =~ ~s(class="shrink-0 size-4 opacity-50")
      # Lucide chevron-down's path
      assert svg =~ ~s(d="m6 9 6 6 6-6")
    end

    test "label renders a visually hidden ui-select-label" do
      html = select_html(label: "Fruit")
      assert classes(html, "ui-select-label") == ["sr-only"]
      assert html =~ ~r{<ui-select-label[^>]*>Fruit</ui-select-label>}
      refute select_html() =~ "<ui-select-label"
    end

    test "the button has its name before the script arrives" do
      html = select_html(label: "Fruit")
      assert attr_of(html, "ui-select-label", "id") == "fruit-label"
      assert attr_of(html, "#fruit-trigger", "aria-labelledby") == "fruit-label"

      # Without a label the text in the button is its name.
      plain = select_html()
      assert attr_of(plain, "#fruit-trigger", "aria-labelledby") == nil
      assert attr_of(plain, "#fruit-trigger > span", "aria-hidden") == nil
    end

    test "disabled and required reach the element and the button" do
      html = select_html(disabled: true, required: true)
      assert attr_of(html, "ui-select", "disabled") == ""
      assert attr_of(html, "ui-select", "required") == ""
      assert attr_of(html, "#fruit-trigger", "disabled") == ""
    end

    test "on_change is encoded on the wrapper with its target" do
      html = select_html(on_change: "picked", target: "#panel")
      encoded = attr_of(html, "[data-moja-root]", "data-moja-on-change")
      assert JSON.decode!(encoded) == [["push", %{"event" => "picked", "target" => "#panel"}]]
    end

    test "parts: items, groups, labels and separators in the inner block" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.select id="food" name="food">
          <.select_group class="g">
            <.select_label>Fruits</.select_label>
            <.select_item value={:apple} class="x">Apple</.select_item>
          </.select_group>
          <.select_separator />
          <.select_item value="carrot" label="Carrot" disabled>Carrot <b>new</b></.select_item>
        </.select>
        """)

      assert attr_of(html, "ui-select-group", "class") == "g"
      assert "text-muted-foreground" in classes(html, "ui-select-group-label")
      assert attr_of(html, ~s(ui-select-item[value="apple"]), "class") =~ ~r/(^| )x$/

      assert classes(html, "ui-select-separator") ==
               ~w(pointer-events-none -mx-1 my-1 h-px bg-border)

      assert attr_of(html, ~s(ui-select-item[value="carrot"]), "label") == "Carrot"
      assert attr_of(html, ~s(ui-select-item[value="carrot"]), "disabled") == ""
    end

    test "an option in an unknown shape raises" do
      assert_raise ArgumentError, ~r/select expects an option/, fn ->
        select_html([], [{"a", "b", "c"}])
      end
    end
  end

  describe "with a form field" do
    defp field_html(params, errors, used?) do
      form = to_form(params, as: :order, errors: errors)
      form = if used?, do: form, else: %{form | params: %{}}
      assigns = %{form: form, options: @fruits}

      rendered_to_string(~H"""
      <.select id="order-fruit" field={@form[:fruit]} options={@options} />
      """)
    end

    test "name and value come from the field" do
      html = field_html(%{"fruit" => "mango"}, [], true)
      assert attr_of(html, "ui-select", "name") == "order[fruit]"
      assert attr_of(html, "[data-moja-root]", "data-moja-value") == "mango"
      assert attr_of(html, "#order-fruit-trigger", "aria-invalid") == nil
    end

    test "aria-invalid on the trigger when the field is used and has an error" do
      html = field_html(%{"fruit" => ""}, [fruit: {"can't be blank", []}], true)
      assert attr_of(html, "#order-fruit-trigger", "aria-invalid") == "true"
      assert "aria-invalid:border-destructive" in classes(html, "#order-fruit-trigger")
    end

    test "no aria-invalid while the field is unused, even with an error" do
      html = field_html(%{}, [fruit: {"can't be blank", []}], false)
      assert attr_of(html, "#order-fruit-trigger", "aria-invalid") == nil
    end
  end

  describe "text" do
    test "the placeholder in English" do
      with_locale("en", fn ->
        html = select_html()
        assert attr_of(html, "ui-select", "placeholder") == "Select an option"

        assert html =~
                 ~r{<ui-select-value[^>]*></ui-select-value>\s*<span[^>]*>\s*Select an option\s*</span>}
      end)
    end

    test "the placeholder in Kiswahili" do
      with_locale("sw", fn ->
        html = select_html()
        assert attr_of(html, "ui-select", "placeholder") == "Chagua chaguo"
        refute html =~ "Select an option"
      end)
    end

    test "the caller's placeholder wins" do
      with_locale("sw", fn ->
        assert attr_of(select_html(placeholder: "Pick"), "ui-select", "placeholder") == "Pick"
      end)
    end
  end

  describe "the form example" do
    import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

    @endpoint MojaUIDocsWeb.Endpoint

    test "MojaUI.Test.change_value/4 delivers the value to phx-change" do
      conn = build_conn()
      {:ok, view, html} = live(conn, "/examples/select/form")

      assert attr_of(html, "#form-fruit", "name") == "fruit"
      assert attr_of(html, "#form-fruit", "data-moja-el") == ""

      html = change_value(view, "#fruit-form", "fruit", "apple")
      assert html =~ ~r{<span id="form-chosen"[^>]*>apple</span>}
      assert attr_of(html, "[data-moja-root]", "data-moja-value") == "apple"
    end

    test "every select example renders in both languages" do
      conn = build_conn()

      for example <- ~w(basic form groups server_value many_options filter) do
        {:ok, _view, html} = live(conn, "/examples/select/#{example}?locale=en")
        assert html =~ "<ui-select", example

        {:ok, _view, sw} = live(conn, "/examples/select/#{example}?locale=sw")
        assert sw =~ "<ui-select", example
      end

      {:ok, _view, sw} = live(conn, "/examples/select/basic?locale=sw")
      assert sw =~ "Chagua tunda"
      assert sw =~ "Tufaha"
      refute sw =~ "Select a fruit"
    end
  end
end
