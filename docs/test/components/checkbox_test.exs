defmodule MojaUIDocs.Components.CheckboxTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.{Checkbox, Field}

  defp render_checkbox(extra) do
    assigns = %{extra: extra}

    rendered_to_string(~H"""
    <Checkbox.checkbox {@extra} />
    """)
  end

  defp user_form(params, errors \\ []), do: to_form(params, as: "user", errors: errors)

  defp text_of(html, selector),
    do:
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(selector)
      |> LazyHTML.text()
      |> String.trim()

  defp render_field_form(form, extra \\ []) do
    assigns = %{form: form, extra: extra}

    rendered_to_string(~H"""
    <Field.field :let={c} field={@form[:terms]} label="Terms" orientation="horizontal" {@extra}>
      <Checkbox.checkbox {c} />
    </Field.field>
    """)
  end

  describe "the box" do
    test "is shadcn's checkbox: size-4, rounded-xs, bordered, with a shadow" do
      html = render_checkbox(id: "terms", name: "terms")
      classes = classes(html, "input[type=checkbox]")

      for class <-
            ~w(peer size-4 shrink-0 appearance-none rounded-xs border border-muted-foreground
                      shadow-xs checked:border-primary checked:bg-primary dark:bg-input/30
                      dark:checked:bg-primary) do
        assert class in classes, "missing #{class}"
      end

      assert attr_of(html, "input[type=checkbox]", "data-slot") == "checkbox"
      assert attr_of(html, "input[type=checkbox]", "type") == "checkbox"
      refute "rounded-md" in classes
      refute "rounded-full" in classes
    end

    test "draws no focus ring of its own: the global outline does it" do
      classes = classes(render_checkbox(id: "terms"), "input[type=checkbox]")

      refute "outline-none" in classes
      refute Enum.any?(classes, &String.contains?(&1, "ring-ring"))
      refute "focus-visible:ring-[3px]" in classes
      refute "focus-visible:border-ring" in classes
    end

    test "keeps shadcn's aria-invalid classes and its disabled classes" do
      classes = classes(render_checkbox(id: "terms"), "input[type=checkbox]")

      assert "aria-invalid:border-destructive" in classes
      assert "aria-invalid:ring-destructive/20" in classes
      assert "dark:aria-invalid:ring-destructive/40" in classes
      assert "disabled:cursor-not-allowed" in classes
      assert "disabled:opacity-50" in classes
    end

    test "the tick is a Lucide check that CSS shows when the input is checked" do
      html = render_checkbox(id: "terms")

      assert "peer-checked:visible" in classes(html, "svg")
      assert "invisible" in classes(html, "svg")
      assert "size-3.5" in classes(html, "svg")
      assert "text-primary-foreground" in classes(html, "svg")
      assert attr_of(html, "svg", "aria-hidden") == "true"
      assert attr_of(html, "svg path", "d") == "M20 6 9 17l-5-5"
    end

    test "sits first in a horizontal field, as shadcn's checkbox does" do
      html = render_checkbox(id: "terms")
      assert "group-data-[orientation=horizontal]/field:order-first" in classes(html, "span")
    end

    test "the caller's class wins and is merged onto the input" do
      classes =
        classes(render_checkbox(id: "x", class: "size-5 border-primary"), "input[type=checkbox]")

      assert "size-5" in classes
      refute "size-4" in classes
      assert "rounded-xs" in classes
    end
  end

  describe "state and form values" do
    test "a single box sends false first, and is unchecked and valued true" do
      html = render_checkbox(id: "terms", name: "terms")

      assert attr_of(html, "input[type=hidden]", "name") == "terms"
      assert attr_of(html, "input[type=hidden]", "value") == "false"
      assert attr_of(html, "input[type=checkbox]", "name") == "terms"
      assert attr_of(html, "input[type=checkbox]", "value") == "true"
      assert attr_of(html, "input[type=checkbox]", "checked") == nil
    end

    test "checked, or a form value of true or \"true\", checks the box" do
      assert attr_of(render_checkbox(name: "a", checked: true), "input[type=checkbox]", "checked") ==
               ""

      assert attr_of(render_checkbox(name: "a", value: true), "input[type=checkbox]", "checked") ==
               ""

      assert attr_of(render_checkbox(name: "a", value: "true"), "input[type=checkbox]", "checked") ==
               ""

      assert attr_of(
               render_checkbox(name: "a", value: "false"),
               "input[type=checkbox]",
               "checked"
             ) == nil

      assert attr_of(render_checkbox(name: "a", value: false), "input[type=checkbox]", "checked") ==
               nil
    end

    test "an explicit checked wins over the value" do
      html = render_checkbox(name: "a", value: "true", checked: false)
      assert attr_of(html, "input[type=checkbox]", "checked") == nil
    end

    test "a box in a group submits its own value and sends no hidden false" do
      html = render_checkbox(name: "roles[]", value: "admin", checked: true)

      assert attr_of(html, "input[type=checkbox]", "value") == "admin"
      assert attr_of(html, "input[type=checkbox]", "checked") == ""
      assert attr_of(html, "input[type=hidden]", "name") == nil
    end

    test "hidden_input can be forced either way" do
      assert attr_of(
               render_checkbox(name: "a", hidden_input: false),
               "input[type=hidden]",
               "name"
             ) == nil

      assert attr_of(
               render_checkbox(name: "roles[]", value: "x", hidden_input: true),
               "input[type=hidden]",
               "value"
             ) == "false"
    end

    test "no name, no hidden input" do
      assert attr_of(render_checkbox(id: "x"), "input[type=hidden]", "name") == nil
    end

    test "disabled disables both the box and its hidden input" do
      html = render_checkbox(name: "a", disabled: true)

      assert attr_of(html, "input[type=checkbox]", "disabled") == ""
      assert attr_of(html, "input[type=hidden]", "disabled") == ""
    end

    test "aria-label, phx-* and form are spread on the input" do
      html = render_checkbox(id: "x", "aria-label": "Agree", "phx-click": "go", form: "f1")

      assert attr_of(html, "input[type=checkbox]", "aria-label") == "Agree"
      assert attr_of(html, "input[type=checkbox]", "phx-click") == "go"
      assert attr_of(html, "input[type=checkbox]", "form") == "f1"
    end
  end

  describe "indeterminate" do
    test "shows a dash, is not checked, and is described as partly selected" do
      html = render_checkbox(id: "all", indeterminate: true, checked: true)

      assert attr_of(html, "input[type=checkbox]", "data-indeterminate") == "true"
      assert attr_of(html, "input[type=checkbox]", "checked") == nil
      assert attr_of(html, "input[type=checkbox]", "aria-describedby") == "all-mixed"
      assert attr_of(html, "svg path", "d") == "M5 12h14"
      assert "peer-data-[indeterminate=true]:block" in classes(html, "svg")
      assert "data-[indeterminate=true]:bg-primary" in classes(html, "input[type=checkbox]")
      assert "sr-only" in classes(html, "#all-mixed")
    end

    test "aria-checked is never set: axe rejects mixed on a native checkbox" do
      html = render_checkbox(id: "all", indeterminate: true)
      assert attr_of(html, "input[type=checkbox]", "aria-checked") == nil
    end

    test "the description is joined to the caller's own aria-describedby" do
      html = render_checkbox(id: "all", indeterminate: true, "aria-describedby": "help")
      assert attr_of(html, "input[type=checkbox]", "aria-describedby") == "help all-mixed"
    end

    test "the description is English by default and Kiswahili on request" do
      en = with_locale("en", fn -> render_checkbox(id: "all", indeterminate: true) end)
      sw = with_locale("sw", fn -> render_checkbox(id: "all", indeterminate: true) end)

      assert text_of(en, "#all-mixed") == "Partly selected"
      assert text_of(sw, "#all-mixed") == "Imechaguliwa kwa sehemu"
    end

    test "an indeterminate box without an id raises" do
      assert_raise ArgumentError, ~r/needs an `id`/, fn ->
        render_checkbox(indeterminate: true)
      end
    end

    test "a plain box has no data-indeterminate, no description and no tick swap" do
      html = render_checkbox(id: "x")

      assert attr_of(html, "input[type=checkbox]", "aria-checked") == nil
      assert attr_of(html, "input[type=checkbox]", "data-indeterminate") == nil
      assert attr_of(html, "input[type=checkbox]", "aria-describedby") == nil
      assert attr_of(html, "svg path", "d") == "M20 6 9 17l-5-5"
    end
  end

  describe "with a form field" do
    test "id, name and state come from the field" do
      assigns = %{form: user_form(%{"terms" => "true"})}

      html =
        rendered_to_string(~H"""
        <Checkbox.checkbox field={@form[:terms]} />
        """)

      assert attr_of(html, "input[type=checkbox]", "id") == "user_terms"
      assert attr_of(html, "input[type=checkbox]", "name") == "user[terms]"
      assert attr_of(html, "input[type=checkbox]", "checked") == ""
      assert attr_of(html, "input[type=hidden]", "name") == "user[terms]"
      assert attr_of(html, "input[type=checkbox]", "aria-invalid") == nil
    end

    test "a false field value is unchecked" do
      assigns = %{form: user_form(%{"terms" => "false"})}

      html =
        rendered_to_string(~H"""
        <Checkbox.checkbox field={@form[:terms]} />
        """)

      assert attr_of(html, "input[type=checkbox]", "checked") == nil
    end

    test "a list field with the box's own value decides by membership" do
      assigns = %{form: user_form(%{"roles" => ["admin", "editor"]})}

      html =
        rendered_to_string(~H"""
        <Checkbox.checkbox field={@form[:roles]} value="admin" />
        <Checkbox.checkbox field={@form[:roles]} value="viewer" />
        """)

      [admin, viewer] =
        html
        |> LazyHTML.from_fragment()
        |> LazyHTML.query("input[type=checkbox]")
        |> Enum.to_list()

      assert LazyHTML.attribute(admin, "checked") == [""]
      assert LazyHTML.attribute(viewer, "checked") == []
      assert LazyHTML.attribute(admin, "value") == ["admin"]
    end

    test "a used field with an error is aria-invalid" do
      assigns = %{form: user_form(%{"terms" => "false"}, terms: {"must be accepted", []})}

      html =
        rendered_to_string(~H"""
        <Checkbox.checkbox field={@form[:terms]} />
        """)

      assert attr_of(html, "input[type=checkbox]", "aria-invalid") == "true"
    end

    test "an unused field with an error is not aria-invalid" do
      untouched = user_form(%{"_unused_terms" => ""}, terms: {"must be accepted", []})
      no_params = user_form(%{}, terms: {"must be accepted", []})

      for {name, form} <- [untouched: untouched, no_params: no_params] do
        assigns = %{form: form}

        html =
          rendered_to_string(~H"""
          <Checkbox.checkbox field={@form[:terms]} />
          """)

        assert attr_of(html, "input[type=checkbox]", "aria-invalid") == nil,
               "#{name} showed an error"
      end
    end

    test "a used field with no errors is not aria-invalid" do
      assigns = %{form: user_form(%{"terms" => "true"})}

      html =
        rendered_to_string(~H"""
        <Checkbox.checkbox field={@form[:terms]} />
        """)

      assert attr_of(html, "input[type=checkbox]", "aria-invalid") == nil
    end
  end

  describe "inside <.field>" do
    test "the label is for the box, and an error is announced through aria-describedby" do
      html = render_field_form(user_form(%{"terms" => "false"}, terms: {"must be accepted", []}))

      assert attr_of(html, "label", "for") == "user_terms"
      assert attr_of(html, "input[type=checkbox]", "id") == "user_terms"
      assert attr_of(html, "input[type=checkbox]", "aria-invalid") == "true"
      assert attr_of(html, "input[type=checkbox]", "aria-describedby") == "user_terms-error"
      assert attr_of(html, "[role=alert]", "id") == "user_terms-error"
    end

    test "no error before the field is used" do
      html =
        render_field_form(user_form(%{"_unused_terms" => ""}, terms: {"must be accepted", []}))

      assert attr_of(html, "input[type=checkbox]", "aria-invalid") == nil
      assert attr_of(html, "input[type=checkbox]", "aria-describedby") == nil
      assert attr_of(html, "[role=alert]", "id") == nil
    end

    test "a description is named by aria-describedby, and the state comes through" do
      html = render_field_form(user_form(%{"terms" => "true"}), description: "Read them first.")

      assert attr_of(html, "input[type=checkbox]", "aria-describedby") == "user_terms-description"
      assert attr_of(html, "input[type=checkbox]", "checked") == ""
    end

    test "a disabled field disables the box" do
      html = render_field_form(user_form(%{}), disabled: true)
      assert attr_of(html, "input[type=checkbox]", "disabled") == ""
    end
  end

  describe "the examples" do
    alias MojaUI.Examples.Checkbox.{Basic, Disabled, Indeterminate, WithField}

    test "basic is English by default and Kiswahili on request" do
      with_locale("en", fn ->
        html = render_component(Basic, id: "example")
        assert html =~ "Accept terms and conditions"
        refute html =~ "Kubali masharti"
      end)

      with_locale("sw", fn ->
        html = render_component(Basic, id: "example")
        assert html =~ "Kubali masharti na vigezo"
        refute html =~ "Accept terms"
      end)
    end

    test "basic wires each label to its box" do
      html = with_locale("en", fn -> render_component(Basic, id: "example") end)

      assert attr_of(html, ~s(label[for="example-terms"]), "for") == "example-terms"
      assert attr_of(html, "#example-terms", "type") == "checkbox"
      assert attr_of(html, "#example-news", "checked") == ""
    end

    test "disabled boxes are disabled, and the checked one stays checked" do
      html = with_locale("sw", fn -> render_component(Disabled, id: "example") end)

      assert attr_of(html, "#example-off", "disabled") == ""
      assert attr_of(html, "#example-on", "checked") == ""
      assert html =~ "Haipatikani"
    end

    test "with_field shows a description and an error, in both languages" do
      en = with_locale("en", fn -> render_component(WithField, id: "example") end)
      sw = with_locale("sw", fn -> render_component(WithField, id: "example") end)

      assert attr_of(en, "#example-terms", "aria-invalid") == "true"

      assert attr_of(en, "#example-terms", "aria-describedby") ==
               "example-terms-description example-terms-error"

      assert en =~ "You must accept the terms."
      assert sw =~ "Lazima ukubali masharti."
      assert attr_of(en, "#example-news", "aria-invalid") == nil
    end

    test "the indeterminate example starts with one row picked, so the top box is mixed" do
      html = with_locale("en", fn -> render_component(Indeterminate, id: "example") end)

      assert attr_of(html, "#example-all", "data-indeterminate") == "true"
      assert attr_of(html, "#example-all", "aria-describedby") == "example-all-mixed"
      assert attr_of(html, "#example-tue", "checked") == ""
      assert attr_of(html, "#example-mon", "checked") == nil
    end

    test "every example is Kiswahili on request" do
      for module <- [Basic, Disabled, Indeterminate, WithField] do
        en = with_locale("en", fn -> render_component(module, id: "example") end)
        sw = with_locale("sw", fn -> render_component(module, id: "example") end)
        assert en != sw, "#{inspect(module)} did not change with the locale"
      end
    end
  end

  describe "size, mark and tone" do
    test "the defaults add nothing" do
      assert render_checkbox(id: "x") ==
               render_checkbox(id: "x", size: "default", mark: "check", tone: "primary")
    end

    test "a size changes the box, its wrapper and the mark together" do
      for {size, box, mark} <- [{"sm", "size-3.5", "size-3"}, {"lg", "size-5", "size-4"}] do
        html = render_checkbox(id: "x", size: size)
        assert box in classes(html, "input[type=checkbox]")
        assert box in classes(html, "[data-slot=checkbox-wrapper]")
        assert mark in classes(html, "svg")
        refute "size-4" in classes(html, "input[type=checkbox]")
      end
    end

    test "mark x draws a cross; a tone replaces the colour in both themes" do
      refute render_checkbox(id: "x", mark: "x") =~ "M20 6 9 17l-5-5"

      html = render_checkbox(id: "x", tone: "success")
      box = classes(html, "input[type=checkbox]")
      assert "checked:bg-success" in box
      assert "dark:checked:bg-success" in box
      refute "checked:bg-primary" in box
      refute "dark:checked:bg-primary" in box
      assert "text-success-foreground" in classes(html, "svg")
    end

    test "an unknown tone raises" do
      assert_raise ArgumentError, ~r/invalid value "loud" for attribute tone/, fn ->
        render_checkbox(id: "x", tone: "loud")
      end
    end
  end
end
