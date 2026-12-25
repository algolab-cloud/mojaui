defmodule MojaUIDocs.Components.ComboboxTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Combobox
  import MojaUI.Components.Field

  @fruits [{"Apple", "apple"}, {"Banana", "banana"}, {"Mango", "mango"}]

  defp render_combobox(assigns) do
    rendered_to_string(~H"""
    <.combobox id="fruit" name="fruit" options={@options} {@attrs} />
    """)
  end

  defp combobox_html(attrs \\ [], options \\ @fruits) do
    render_combobox(%{options: options, attrs: Map.new(attrs)})
  end

  defp root(html, name), do: attr_of(html, "[data-moja-root]", name)

  describe "markup" do
    test "the element keeps the caller's id; the wrapper's id is derived from it" do
      html = combobox_html()

      assert attr_of(html, "ui-combobox", "id") == "fruit"
      assert root(html, "id") =~ ~r/^fruit-[0-9a-z]+$/
      assert root(html, "data-moja-id") == "fruit"
      assert root(html, "data-moja-combobox") == "button"
      assert attr_of(html, "#fruit-trigger", "type") == "button"
      assert attr_of(html, "ui-combobox-content", "id") == "fruit-content"
      assert attr_of(html, "ui-combobox-list", "id") == "fruit-list"
      assert attr_of(html, "ui-combobox-input input", "id") == "fruit-search"
    end

    test "the wrapper is ignored by patches and marked as a moja root" do
      html = combobox_html()
      assert root(html, "phx-update") == "ignore"
      assert root(html, "data-moja-root") == "ignore"
      assert attr_of(html, "ui-combobox", "data-moja-el") == ""
    end

    test "static options: filtered in the browser, rendered as items" do
      html = combobox_html()
      assert attr_of(html, "ui-combobox", "filter") == "contains"
      assert attr_of(html, "ui-combobox", "auto-highlight") == ""
      assert root(html, "data-moja-on-search") == nil
      assert root(html, "data-moja-items") == ""
      refute html =~ "<template"
      refute html =~ "<ui-combobox-status"

      assert [_, _, _] = Regex.scan(~r/<ui-combobox-item[\s>]/, html)
      assert attr_of(html, ~s(ui-combobox-item[value="banana"]), "label") == "Banana"
    end

    test "options from tuples, a keyword list, atoms and groups" do
      tuples = combobox_html([], [{"apple", "apple"}, {"banana", "banana"}])
      keyword = combobox_html([], apple: "apple", banana: "banana")
      atoms = combobox_html([], [:apple, :banana])
      items = fn html -> Regex.scan(~r/<ui-combobox-item[\s>][^>]*>/, html) end
      assert length(items.(tuples)) == 2
      assert items.(tuples) == items.(keyword)
      assert items.(tuples) == items.(atoms)

      grouped =
        combobox_html([], [
          {"Fruits", [[key: "Kiwi", value: "kiwi", disabled: true]]},
          {"Vegetables", [{"Carrot", "carrot"}]}
        ])

      assert [_, _] = Regex.scan(~r/<ui-combobox-group[\s>]/, grouped)
      assert grouped =~ ~r{<ui-combobox-group-label[^>]*>\s*Fruits\s*</ui-combobox-group-label>}
      assert attr_of(grouped, ~s(ui-combobox-item[value="kiwi"]), "disabled") == ""
    end

    test "the value: data-moja-value, default-value and the button's label" do
      html = combobox_html(value: "banana")
      assert root(html, "data-moja-value") == "banana"
      assert attr_of(html, "ui-combobox", "default-value") == "banana"
      assert html =~ ~r{<span data-moja-combobox-value[^>]*>Banana</span>}
      assert attr_of(html, "#fruit-trigger", "data-placeholder") == nil

      html = combobox_html(value: :mango)
      assert root(html, "data-moja-value") == "mango"

      html = combobox_html()
      assert root(html, "data-moja-value") == ""
      assert attr_of(html, "#fruit-trigger", "data-placeholder") == ""
    end

    test "a new options list gives the wrapper a new id; a new value or an error does not" do
      a = root(combobox_html(), "id")
      refute a == root(combobox_html([], [{"Apple", "apple"}]), "id")
      assert a == root(combobox_html(value: "apple"), "id")
      assert a == root(combobox_html("aria-invalid": "true", "aria-describedby": "x"), "id")
    end

    test "button: the input's box, h-9 by default and h-8 with size sm, chevrons-up-down" do
      html = combobox_html()
      button = classes(html, "#fruit-trigger")

      for class <-
            ~w(h-9 w-full rounded-md border border-input bg-transparent px-3 py-1 text-sm shadow-xs dark:bg-input/30 aria-invalid:border-destructive) do
        assert class in button, "#{class} missing from #{inspect(button)}"
      end

      refute "outline-none" in button
      refute Enum.any?(button, &String.contains?(&1, "ring-ring/50"))

      [markup] = Regex.run(~r{<button[^>]*id="fruit-trigger".*?</button>}s, html)
      assert markup =~ ~s(class="shrink-0 size-4 opacity-50")
      assert markup =~ ~s(d="m7 15 5 5 5-5")

      small = classes(combobox_html(size: "sm"), "#fruit-trigger")
      assert "h-8" in small
      refute "h-9" in small
    end

    test "the caller's class is merged into the button and wins" do
      button = classes(combobox_html(class: "w-[200px] h-10"), "#fruit-trigger")
      assert "w-[200px]" in button
      assert "h-10" in button
      refute "w-full" in button
      refute "h-9" in button
    end

    test "the popup: as wide as the button, anchored to it, 4 px below, start-aligned" do
      html = combobox_html()
      assert attr_of(html, "ui-combobox-content", "anchor") == "#fruit-trigger"
      assert attr_of(html, "ui-combobox-content", "side") == "bottom"
      assert attr_of(html, "ui-combobox-content", "align") == "start"
      assert attr_of(html, "ui-combobox-content", "side-offset") == "4"
      assert attr_of(html, "ui-combobox-content", "hidden") == ""

      content = classes(html, "ui-combobox-content")

      for class <-
            ~w[w-(--anchor-width) rounded-md border bg-popover text-popover-foreground shadow-md p-0] do
        assert class in content, "#{class} missing from #{inspect(content)}"
      end
    end

    test "the search row: Lucide search, shadcn's command input, autofocus" do
      html = combobox_html()

      assert ~w(flex h-9 items-center gap-2 border-b px-3) --
               classes(html, "[data-slot=command-input-wrapper]") == []

      assert attr_of(html, "#fruit-search", "autofocus") == ""
      assert attr_of(html, "#fruit-search", "autocomplete") == "off"
      assert "placeholder:text-muted-foreground" in classes(html, "#fruit-search")

      assert html =~
               ~r{data-slot="command-input-wrapper".*?<svg[^>]*class="shrink-0 size-4 opacity-50"}s
    end

    test "items: rounded-sm px-2 py-1.5, accent highlight, a Lucide check at the end" do
      html = combobox_html()
      item = classes(html, "ui-combobox-item")

      for class <- ~w(rounded-sm px-2 py-1.5 text-sm outline-hidden data-highlighted:bg-accent) do
        assert class in item, "#{class} missing from #{inspect(item)}"
      end

      refute "pl-2" in item
      assert "ms-auto" in classes(html, "ui-combobox-item-indicator")
      assert html =~ ~r{<ui-combobox-item-indicator[^>]*>\s*<svg[^>]*class="shrink-0 size-4"}
      assert html =~ ~s(d="M20 6 9 17l-5-5")
    end

    test "label renders a visually hidden ui-combobox-label that names the button" do
      html = combobox_html(label: "Fruit")
      assert classes(html, "ui-combobox-label") == ["sr-only"]
      assert attr_of(html, "ui-combobox-label", "id") == "fruit-label"
      assert attr_of(html, "#fruit-trigger", "aria-labelledby") == "fruit-label fruit-trigger"
      assert attr_of(html, "#fruit-search", "aria-labelledby") == "fruit-label"
      assert attr_of(html, "#fruit-search", "aria-label") == "Fruit"
      refute combobox_html() =~ "<ui-combobox-label"
    end

    test "disabled, required and multiple" do
      html = combobox_html(disabled: true, required: true)
      assert attr_of(html, "ui-combobox", "disabled") == ""
      assert attr_of(html, "ui-combobox", "required") == ""
      assert attr_of(html, "#fruit-trigger", "disabled") == ""

      html = combobox_html(multiple: true, value: ["apple", :mango])
      assert attr_of(html, "ui-combobox", "multiple") == ""
      assert attr_of(html, "ui-combobox", "name") == "fruit[]"
      assert root(html, "data-moja-value") == ~s(["apple","mango"])
      assert attr_of(html, "ui-combobox", "default-value") == "apple, mango"
      assert html =~ ~r{<span data-moja-combobox-value[^>]*>Apple, Mango</span>}
    end

    test "on_change is encoded on the wrapper with its target" do
      html = combobox_html(on_change: "picked", target: "#panel")
      encoded = root(html, "data-moja-on-change")
      assert JSON.decode!(encoded) == [["push", %{"event" => "picked", "target" => "#panel"}]]
    end

    test "an option or a value in an unknown shape raises" do
      assert_raise ArgumentError, ~r/combobox expects an option/, fn ->
        combobox_html([], [{"a", "b", "c"}])
      end

      assert_raise ArgumentError, ~r/combobox expects value/, fn ->
        combobox_html(value: %{a: 1})
      end
    end
  end

  describe "server search" do
    defp search_html(attrs) do
      assigns = %{attrs: Map.new(attrs)}

      rendered_to_string(~H"""
      <.combobox id="town" name="town" on_search="search" {@attrs} />
      """)
    end

    test "on_search, the debounce and server filtering" do
      html = search_html(target: "#panel")
      encoded = root(html, "data-moja-on-search")
      assert JSON.decode!(encoded) == [["push", %{"event" => "search", "target" => "#panel"}]]
      assert root(html, "data-moja-debounce") == "250"
      assert attr_of(html, "ui-combobox", "filter") == "false"
      assert root(search_html(debounce: 400), "data-moja-debounce") == "400"
    end

    test "items with seq in one JSON attribute; a plain list has no seq" do
      html =
        search_html(
          items: %{seq: 7, items: [{"Arusha", "arusha"}, %{label: "Moshi", value: :moshi}]}
        )

      assert JSON.decode!(root(html, "data-moja-items")) == %{
               "seq" => 7,
               "items" => [
                 %{"label" => "Arusha", "value" => "arusha"},
                 %{"label" => "Moshi", "value" => "moshi"}
               ]
             }

      html = search_html(items: [{"Arusha", "arusha"}])

      assert JSON.decode!(root(html, "data-moja-items")) == %{
               "items" => [%{"label" => "Arusha", "value" => "arusha"}]
             }
    end

    test "a value outside the results shows value_label" do
      html = search_html(value: "wete", value_label: "Wete", items: %{seq: 1, items: []})
      assert root(html, "data-moja-value-label") == "Wete"
      assert html =~ ~r{<span data-moja-combobox-value[^>]*>Wete</span>}
    end

    test "the item template, the status part and the texts for the runtime" do
      html = search_html([])
      assert html =~ ~r{<template>\s*<ui-combobox-item}
      assert attr_of(html, "ui-combobox-status", "id") == "town-status"

      texts = JSON.decode!(root(html, "data-moja-text"))
      assert texts["results"] == "{count} results"
      assert texts["one_result"] == "1 result"
    end
  end

  describe "with a form field" do
    defp field_html(params, errors, used?) do
      form = to_form(params, as: :order, errors: errors)
      form = if used?, do: form, else: %{form | params: %{}}
      assigns = %{form: form, options: @fruits}

      rendered_to_string(~H"""
      <.combobox id="order-fruit" field={@form[:fruit]} options={@options} />
      """)
    end

    test "name and value come from the field" do
      html = field_html(%{"fruit" => "mango"}, [], true)
      assert attr_of(html, "ui-combobox", "name") == "order[fruit]"
      assert root(html, "data-moja-value") == "mango"
      assert attr_of(html, "#order-fruit-trigger", "aria-invalid") == nil
      assert root(html, "data-moja-invalid") == "false"
    end

    test "aria-invalid on the button when the field is used and has an error" do
      html = field_html(%{"fruit" => ""}, [fruit: {"can't be blank", []}], true)
      assert attr_of(html, "#order-fruit-trigger", "aria-invalid") == "true"
      assert root(html, "data-moja-invalid") == "true"
    end

    test "no aria-invalid while the field is unused, even with an error" do
      html = field_html(%{}, [fruit: {"can't be blank", []}], false)
      assert attr_of(html, "#order-fruit-trigger", "aria-invalid") == nil
    end

    test "inside <.field>: id, label, description and error wiring" do
      form = to_form(%{"fruit" => ""}, as: :order, errors: [fruit: {"can't be blank", []}])
      assigns = %{form: form, options: @fruits}

      html =
        rendered_to_string(~H"""
        <.field :let={c} field={@form[:fruit]} label="Fruit" description="Pick one.">
          <.combobox {c} options={@options} />
        </.field>
        """)

      assert attr_of(html, "label", "for") == "order_fruit"
      assert attr_of(html, "label", "id") == "order_fruit-label"
      assert attr_of(html, "ui-combobox", "id") == "order_fruit"
      assert attr_of(html, "ui-combobox", "name") == "order[fruit]"

      assert attr_of(html, "#order_fruit-trigger", "aria-labelledby") ==
               "order_fruit-label order_fruit-trigger"

      assert attr_of(html, "#order_fruit-search", "aria-labelledby") == "order_fruit-label"
      assert attr_of(html, "#order_fruit-trigger", "aria-invalid") == "true"

      assert attr_of(html, "#order_fruit-trigger", "aria-describedby") ==
               "order_fruit-description order_fruit-error"

      assert root(html, "data-moja-describedby") == "order_fruit-description order_fruit-error"
      assert html =~ "can&#39;t be blank"
    end
  end

  describe "text" do
    test "built-in text in English" do
      with_locale("en", fn ->
        assigns = %{}
        html = rendered_to_string(~H|<.combobox id="t" name="t" on_search="s" />|)
        assert html =~ ~r{<span data-moja-combobox-value[^>]*>Select an option</span>}
        assert attr_of(html, "#t-search", "placeholder") == "Search…"
        assert html =~ ~r{<ui-combobox-empty[^>]*>\s*No results\s*</ui-combobox-empty>}
        assert html =~ ~r{<ui-combobox-status[^>]*>\s*Loading\s*</ui-combobox-status>}

        assert JSON.decode!(attr_of(html, "[data-moja-root]", "data-moja-text"))["no_results"] ==
                 "No results"
      end)
    end

    test "built-in text in Kiswahili" do
      with_locale("sw", fn ->
        assigns = %{}
        html = rendered_to_string(~H|<.combobox id="t" name="t" on_search="s" />|)
        assert html =~ ~r{<span data-moja-combobox-value[^>]*>Chagua chaguo</span>}
        assert attr_of(html, "#t-search", "placeholder") == "Tafuta…"
        assert html =~ ~r{<ui-combobox-empty[^>]*>\s*Hakuna matokeo\s*</ui-combobox-empty>}
        assert html =~ ~r{<ui-combobox-status[^>]*>\s*Inapakia\s*</ui-combobox-status>}

        texts = JSON.decode!(attr_of(html, "[data-moja-root]", "data-moja-text"))
        assert texts["results"] == "Matokeo {count}"
        assert texts["loading"] == "Inapakia"
        refute html =~ "No results"
      end)
    end

    test "the caller's texts win" do
      html =
        combobox_html(placeholder: "Pick", search_placeholder: "Find…", empty_text: "Nothing.")

      assert html =~ ~r{<span data-moja-combobox-value[^>]*>Pick</span>}
      assert attr_of(html, "#fruit-search", "placeholder") == "Find…"
      assert html =~ ~r{<ui-combobox-empty[^>]*>\s*Nothing.\s*</ui-combobox-empty>}
    end
  end

  describe "typed into, clear, slots" do
    test "the field is on the page, anchors the list and carries the error" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.combobox
          id="t"
          name="t"
          variant="input"
          clearable
          aria-invalid="true"
          aria-describedby="t-error"
          class="max-w-sm"
          options={[{"Arusha", "arusha"}]}
        >
          <:leading><i id="lead"></i></:leading>
        </.combobox>
        """)

      assert attr_of(html, "#t-box ui-combobox-input > input", "id") == "t-search"
      assert attr_of(html, "#t-search", "aria-invalid") == "true"
      assert attr_of(html, "#t-search", "aria-describedby") == "t-error"
      assert attr_of(html, "ui-combobox-content", "anchor") == "#t-box"
      assert attr_of(html, "#t-box > i", "id") == "lead"
      assert "max-w-sm" in classes(html, "#t-box")
      assert "min-h-9" in classes(html, "#t-box")
    end

    test "chips with multiple, and the names in both languages" do
      assigns = %{}

      render = fn ->
        rendered_to_string(~H"""
        <.combobox
          id="t"
          name="t"
          variant="input"
          multiple
          clearable
          options={["a"]}
          value={["a"]}
        />
        """)
      end

      html = with_locale("en", render)
      assert attr_of(html, "ui-combobox-chips input", "id") == "t-search"
      assert attr_of(html, "#t-clear", "aria-label") == "Clear selection"
      assert attr_of(html, "#t-trigger", "aria-label") == "Show options"
      assert attr_of(html, "[data-moja-root]", "data-moja-remove-text") == "Remove {label}"

      html = with_locale("sw", render)
      assert attr_of(html, "#t-clear", "aria-label") == "Ondoa uchaguzi"
      assert attr_of(html, "#t-trigger", "aria-label") == "Onyesha chaguo"
      assert attr_of(html, "[data-moja-root]", "data-moja-remove-text") == "Ondoa {label}"
    end

    test "the item slot gets the option as passed, in and out of a group; keywords match too" do
      assigns = %{
        options: [
          %{label: "Amina", value: "amina", role: "Owner", keywords: ["boss", "am"]},
          {"More", [%{label: "Juma", value: "juma", role: "Viewer"}]}
        ]
      }

      html =
        rendered_to_string(~H"""
        <.combobox id="t" name="t" options={@options} separators auto_highlight={false}>
          <:item :let={p}><b id={"role-#{p.value}"} data-role={p.role}>{p.label}</b></:item>
        </.combobox>
        """)

      assert attr_of(html, "ui-combobox-item[value=amina] b", "data-role") == "Owner"
      assert attr_of(html, "ui-combobox-group ui-combobox-item b", "data-role") == "Viewer"
      assert attr_of(html, "ui-combobox-item[value=amina]", "keywords") == "boss,am"
      assert attr_of(html, "ui-combobox", "auto-highlight") == nil
      assert html =~ "<ui-combobox-separator"
    end
  end

  describe "the examples" do
    import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

    @endpoint MojaUIDocsWeb.Endpoint

    test "MojaUI.Test.change_value/4 delivers the value to phx-change" do
      {:ok, view, html} = live(build_conn(), "/examples/combobox/form")
      assert attr_of(html, "#order_fruit", "name") == "order[fruit]"

      html = change_value(view, "#order-form", "order[fruit]", "mango")
      assert html =~ ~r{<span id="order-chosen"[^>]*>mango</span>}
      assert attr_of(html, ~s([data-moja-id="order_fruit"]), "data-moja-value") == "mango"
    end

    test "on_search answers with the client's seq" do
      {:ok, view, _html} = live(build_conn(), "/examples/combobox/server_search")

      view
      |> with_target("#example")
      |> render_hook("search", %{"id" => "search-town", "q" => "tabora", "seq" => 4})

      # The example answers after a delay (none for five letters or more).
      Process.sleep(50)
      html = render(view)

      assert JSON.decode!(attr_of(html, ~s([data-moja-id="search-town"]), "data-moja-items")) ==
               %{"seq" => 4, "items" => [%{"label" => "Tabora", "value" => "tabora"}]}
    end

    test "an option with an empty value shows its label and is the value" do
      {:ok, _view, html} = live(build_conn(), "/examples/combobox/filter?locale=en")
      assert attr_of(html, "ui-combobox", "default-value") == ""
      assert attr_of(html, "#filter-town-trigger", "data-placeholder") == nil
      assert html =~ ~r{data-moja-combobox-value[^>]*>All towns<}
    end

    test "every combobox example renders in both languages" do
      for example <- ~w(static server_search form multiple filter) do
        {:ok, _view, html} = live(build_conn(), "/examples/combobox/#{example}?locale=en")
        assert html =~ "<ui-combobox", example

        {:ok, _view, sw} = live(build_conn(), "/examples/combobox/#{example}?locale=sw")
        assert sw =~ "<ui-combobox", example
      end

      {:ok, _view, sw} = live(build_conn(), "/examples/combobox/static?locale=sw")
      assert sw =~ "Chagua tunda"
      assert sw =~ "Tufaha"
      refute sw =~ "Select a fruit"
    end
  end
end
