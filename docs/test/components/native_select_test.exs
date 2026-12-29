defmodule MojaUIDocs.Components.NativeSelectTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.{Field, NativeSelect}

  @fruits [{"Apple", "apple"}, {"Banana", "banana"}, {"Mango", "mango"}]

  defp render_select(extra) do
    assigns = %{extra: extra}

    rendered_to_string(~H"""
    <NativeSelect.native_select {@extra} />
    """)
  end

  defp user_form(params, errors \\ []), do: to_form(params, as: "user", errors: errors)

  defp render_field_form(form, extra \\ []) do
    assigns = %{form: form, extra: extra, fruits: @fruits}

    rendered_to_string(~H"""
    <Field.field :let={c} field={@form[:fruit]} label="Fruit" {@extra}>
      <NativeSelect.native_select {c} options={@fruits} />
    </Field.field>
    """)
  end

  describe "the box" do
    test "is shadcn's native select: h-9, rounded-md, bordered, appearance-none, room for the chevron" do
      html = render_select(id: "fruit", options: @fruits)
      classes = classes(html, "select")

      for class <- ~w(h-9 w-full min-w-0 appearance-none rounded-md border border-input
                      bg-transparent px-3 py-2 pe-9 text-sm shadow-xs dark:bg-input/30
                      dark:hover:bg-input/50) do
        assert class in classes, "missing #{class}"
      end

      assert attr_of(html, "select", "data-slot") == "native-select"
      assert attr_of(html, "select", "data-size") == "default"
      refute "pr-9" in classes
    end

    test "the wrapper is as wide as its column, so it lines up with an input" do
      html = render_select(id: "fruit", options: @fruits)
      wrapper = classes(html, "[data-slot=native-select-wrapper]")

      assert "relative" in wrapper
      assert "w-full" in wrapper
      refute "w-fit" in wrapper
      assert "has-[select:disabled]:opacity-50" in wrapper
    end

    test "the chevron is a Lucide chevron-down at the end edge, and the browser's arrow is off" do
      html = render_select(id: "fruit", options: @fruits)
      icon = classes(html, "[data-slot=native-select-icon]")

      assert attr_of(html, "svg path", "d") == "m6 9 6 6 6-6"
      assert attr_of(html, "svg", "aria-hidden") == "true"

      for class <- ~w(pointer-events-none absolute end-3.5 top-1/2 size-4 -translate-y-1/2
                      text-muted-foreground opacity-50) do
        assert class in icon, "missing #{class}"
      end

      refute "right-3.5" in icon
      assert "appearance-none" in classes(html, "select")
    end

    test "size sm is h-8 with shadcn's data-size classes" do
      html = render_select(id: "fruit", options: @fruits, size: "sm")

      assert attr_of(html, "select", "data-size") == "sm"
      assert "data-[size=sm]:h-8" in classes(html, "select")
      assert "data-[size=sm]:py-1" in classes(html, "select")
    end

    test "an unknown size raises with the allowed values" do
      assert_raise ArgumentError,
                   ~r/invalid value "huge" for attribute size.*"default", "lg", "sm"/,
                   fn ->
                     render_select(id: "x", size: "huge")
                   end
    end

    test "draws no focus ring of its own: the global outline does it" do
      classes = classes(render_select(id: "x", options: @fruits), "select")

      refute "outline-none" in classes
      refute Enum.any?(classes, &String.contains?(&1, "ring-ring"))
      refute "focus-visible:ring-[3px]" in classes
      refute "focus-visible:border-ring" in classes
    end

    test "keeps shadcn's aria-invalid classes" do
      classes = classes(render_select(id: "x", options: @fruits), "select")

      assert "aria-invalid:border-destructive" in classes
      assert "aria-invalid:ring-destructive/20" in classes
      assert "dark:aria-invalid:ring-destructive/40" in classes
    end

    test "the caller's class goes on the select, and wrapper_class on the wrapper" do
      html = render_select(id: "x", options: @fruits, class: "h-12", wrapper_class: "w-48")

      assert "h-12" in classes(html, "select")
      refute "h-9" in classes(html, "select")
      assert "w-48" in classes(html, "[data-slot=native-select-wrapper]")
      refute "w-full" in classes(html, "[data-slot=native-select-wrapper]")
    end

    test "a multiple select has no chevron" do
      html = render_select(id: "x", options: @fruits, multiple: true)

      assert attr_of(html, "select", "multiple") == ""
      assert attr_of(html, "[data-slot=native-select-icon]", "class") == nil
    end
  end

  describe "options" do
    defp option_values(html) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query("option")
      |> Enum.map(fn o ->
        {LazyHTML.text(o) |> String.trim(), LazyHTML.attribute(o, "value") |> List.first()}
      end)
    end

    test "strings, tuples and keyword lists" do
      assert option_values(render_select(id: "x", options: ["Apple", "Banana"])) ==
               [{"Apple", "Apple"}, {"Banana", "Banana"}]

      assert option_values(render_select(id: "x", options: @fruits)) ==
               [{"Apple", "apple"}, {"Banana", "banana"}, {"Mango", "mango"}]

      assert option_values(render_select(id: "x", options: [Apple: "apple"])) ==
               [{"Apple", "apple"}]
    end

    test "the value selects one option" do
      html = render_select(id: "x", options: @fruits, value: "banana")

      selected =
        html
        |> LazyHTML.from_fragment()
        |> LazyHTML.query("option[selected]")
        |> Enum.map(&LazyHTML.text/1)

      assert selected == ["Banana"]
    end

    test "a prompt is an empty first option" do
      html = render_select(id: "x", options: @fruits, prompt: "Choose a fruit")
      assert option_values(html) |> hd() == {"Choose a fruit", ""}
    end

    test "groups render as optgroups with their labels" do
      html =
        render_select(
          id: "x",
          options: [{"Fruit", [{"Apple", "apple"}]}, {"Vegetables", [{"Carrot", "carrot"}]}]
        )

      groups = html |> LazyHTML.from_fragment() |> LazyHTML.query("optgroup") |> Enum.to_list()

      assert Enum.map(groups, &(LazyHTML.attribute(&1, "label") |> List.first())) == [
               "Fruit",
               "Vegetables"
             ]
    end

    test "option and optgroup parts render shadcn's classes" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <NativeSelect.native_select id="x">
          <NativeSelect.native_select_optgroup label="Fruit">
            <NativeSelect.native_select_option value="apple" disabled>
              Apple
            </NativeSelect.native_select_option>
          </NativeSelect.native_select_optgroup>
        </NativeSelect.native_select>
        """)

      assert classes(html, "option") == ["bg-[Canvas]", "text-[CanvasText]"]
      assert classes(html, "optgroup") == ["bg-[Canvas]", "text-[CanvasText]"]
      assert attr_of(html, "option", "value") == "apple"
      assert attr_of(html, "option", "disabled") == ""
      assert attr_of(html, "optgroup", "label") == "Fruit"
    end

    test "disabled, name, aria-label and phx-change are spread on the select" do
      html =
        render_select(
          id: "x",
          name: "fruit",
          disabled: true,
          options: @fruits,
          "aria-label": "Fruit",
          "phx-change": "pick"
        )

      assert attr_of(html, "select", "disabled") == ""
      assert attr_of(html, "select", "name") == "fruit"
      assert attr_of(html, "select", "aria-label") == "Fruit"
      assert attr_of(html, "select", "phx-change") == "pick"
    end
  end

  describe "with a form field" do
    test "id, name and the chosen value come from the field" do
      assigns = %{form: user_form(%{"fruit" => "mango"}), fruits: @fruits}

      html =
        rendered_to_string(~H"""
        <NativeSelect.native_select field={@form[:fruit]} options={@fruits} />
        """)

      assert attr_of(html, "select", "id") == "user_fruit"
      assert attr_of(html, "select", "name") == "user[fruit]"
      assert attr_of(html, "option[selected]", "value") == "mango"
      assert attr_of(html, "select", "aria-invalid") == nil
    end

    test "a multiple select appends [] to the name" do
      assigns = %{form: user_form(%{}), fruits: @fruits}

      html =
        rendered_to_string(~H"""
        <NativeSelect.native_select field={@form[:fruit]} options={@fruits} multiple />
        """)

      assert attr_of(html, "select", "name") == "user[fruit][]"
    end

    test "a used field with an error is aria-invalid" do
      assigns = %{
        form: user_form(%{"fruit" => ""}, fruit: {"can't be blank", []}),
        fruits: @fruits
      }

      html =
        rendered_to_string(~H"""
        <NativeSelect.native_select field={@form[:fruit]} options={@fruits} />
        """)

      assert attr_of(html, "select", "aria-invalid") == "true"
    end

    test "an unused field with an error is not aria-invalid" do
      untouched = user_form(%{"_unused_fruit" => ""}, fruit: {"can't be blank", []})
      no_params = user_form(%{}, fruit: {"can't be blank", []})

      for {name, form} <- [untouched: untouched, no_params: no_params] do
        assigns = %{form: form, fruits: @fruits}

        html =
          rendered_to_string(~H"""
          <NativeSelect.native_select field={@form[:fruit]} options={@fruits} />
          """)

        assert attr_of(html, "select", "aria-invalid") == nil, "#{name} showed an error"
      end
    end

    test "a used field with no errors is not aria-invalid" do
      assigns = %{form: user_form(%{"fruit" => "apple"}), fruits: @fruits}

      html =
        rendered_to_string(~H"""
        <NativeSelect.native_select field={@form[:fruit]} options={@fruits} />
        """)

      assert attr_of(html, "select", "aria-invalid") == nil
    end
  end

  describe "inside <.field>" do
    test "the label is for the select, and an error is announced through aria-describedby" do
      html = render_field_form(user_form(%{"fruit" => ""}, fruit: {"can't be blank", []}))

      assert attr_of(html, "label", "for") == "user_fruit"
      assert attr_of(html, "select", "id") == "user_fruit"
      assert attr_of(html, "select", "aria-invalid") == "true"
      assert attr_of(html, "select", "aria-describedby") == "user_fruit-error"
      assert attr_of(html, "[role=alert]", "id") == "user_fruit-error"
    end

    test "no error before the field is used" do
      html = render_field_form(user_form(%{"_unused_fruit" => ""}, fruit: {"can't be blank", []}))

      assert attr_of(html, "select", "aria-invalid") == nil
      assert attr_of(html, "select", "aria-describedby") == nil
      assert attr_of(html, "[role=alert]", "id") == nil
    end

    test "a description is named by aria-describedby, and a disabled field disables the select" do
      html =
        render_field_form(user_form(%{"fruit" => "apple"}),
          description: "Pick one.",
          disabled: true
        )

      assert attr_of(html, "select", "aria-describedby") == "user_fruit-description"
      assert attr_of(html, "select", "disabled") == ""
    end
  end

  describe "the examples" do
    alias MojaUI.Examples.NativeSelect.{Basic, Disabled, Groups, WithField}

    test "basic is English by default and Kiswahili on request" do
      en = with_locale("en", fn -> render_component(Basic, id: "example") end)
      sw = with_locale("sw", fn -> render_component(Basic, id: "example") end)

      assert en =~ "Choose a fruit"
      assert sw =~ "Chagua tunda"
      assert sw =~ "Tufaha"
      assert attr_of(en, ~s(label[for="example-fruit"]), "for") == "example-fruit"
    end

    test "with_field has an input and a select in one column, and the error on the select" do
      en = with_locale("en", fn -> render_component(WithField, id: "example") end)
      sw = with_locale("sw", fn -> render_component(WithField, id: "example") end)

      assert attr_of(en, "input#example-name", "id") == "example-name"
      assert attr_of(en, "select#example-work", "aria-invalid") == "true"
      assert attr_of(en, "select#example-home", "aria-describedby") == "example-home-description"
      assert en =~ "Choose a country."
      assert sw =~ "Chagua nchi."
    end

    test "groups renders optgroups from options and from parts" do
      html = with_locale("en", fn -> render_component(Groups, id: "example") end)

      assert length(
               html
               |> LazyHTML.from_fragment()
               |> LazyHTML.query("optgroup")
               |> Enum.to_list()
             ) == 4
    end

    test "every example is Kiswahili on request" do
      for module <- [Basic, Disabled, Groups, WithField] do
        en = with_locale("en", fn -> render_component(module, id: "example") end)
        sw = with_locale("sw", fn -> render_component(module, id: "example") end)
        assert en != sw, "#{inspect(module)} did not change with the locale"
      end
    end
  end

  describe "looks" do
    test "outline is the default and adds nothing" do
      assert render_select(id: "x") == render_select(id: "x", variant: "outline")
    end

    test "filled is a grey ground, underline one line in a colour that shows" do
      filled = classes(render_select(id: "x", variant: "filled"), "select")
      assert "bg-muted" in filled
      assert "border-transparent" in filled
      refute "bg-transparent" in filled
      refute "border-input" in filled

      underline = classes(render_select(id: "x", variant: "underline"), "select")
      assert "border-x-0" in underline
      assert "border-t-0" in underline
      assert "border-muted-foreground" in underline
      refute "shadow-xs" in underline
    end

    test "size lg is larger, and an unknown variant raises" do
      large = classes(render_select(id: "x", size: "lg"), "select")
      assert "h-10" in large
      refute "h-9" in large

      assert_raise ArgumentError, ~r/invalid value "loud" for attribute variant/, fn ->
        render_select(id: "x", variant: "loud")
      end
    end
  end
end
