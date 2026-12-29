defmodule MojaUIDocs.Components.TextareaTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.{Field, Textarea}

  defp render_textarea(extra) do
    assigns = %{extra: extra}

    rendered_to_string(~H"""
    <Textarea.textarea {@extra} />
    """)
  end

  defp user_form(params, errors \\ []), do: to_form(params, as: "user", errors: errors)

  defp render_field_form(form, extra \\ []) do
    assigns = %{form: form, extra: extra}

    rendered_to_string(~H"""
    <Field.field :let={c} field={@form[:bio]} label="Bio" {@extra}>
      <Textarea.textarea {c} />
    </Field.field>
    """)
  end

  describe "the box" do
    test "is shadcn's textarea: min-h-16, rounded-md, bordered, with a shadow" do
      html = render_textarea(id: "bio")
      classes = classes(html, "textarea")

      for class <- ~w(flex field-sizing-content min-h-16 w-full rounded-md border border-input
                      bg-transparent px-3 py-2 text-base shadow-xs md:text-sm dark:bg-input/30) do
        assert class in classes, "missing #{class}"
      end

      assert attr_of(html, "textarea", "data-slot") == "textarea"
    end

    test "carries the text-field focus recipe: an inset ring at full opacity" do
      classes = classes(render_textarea(id: "bio"), "textarea")

      assert "outline-none" in classes
      assert "focus-visible:ring-[1.5px]" in classes
      assert "focus-visible:ring-inset" in classes
      assert "focus-visible:ring-ring" in classes
      refute Enum.any?(classes, &String.contains?(&1, "ring-ring/"))
      refute "focus-visible:ring-[3px]" in classes
      refute "focus-visible:border-ring" in classes
    end

    test "keeps shadcn's aria-invalid classes and its disabled classes" do
      classes = classes(render_textarea(id: "bio"), "textarea")

      assert "aria-invalid:border-destructive" in classes
      assert "aria-invalid:ring-destructive/20" in classes
      assert "dark:aria-invalid:ring-destructive/40" in classes
      assert "aria-invalid:focus-visible:ring-destructive" in classes
      assert "disabled:cursor-not-allowed" in classes
      assert "disabled:opacity-50" in classes
    end

    test "has the same border, radius and horizontal padding as an input" do
      textarea = classes(render_textarea(id: "bio"), "textarea")

      assigns = %{}

      input =
        classes(
          rendered_to_string(~H"""
          <MojaUI.Components.Input.input id="x" />
          """),
          "input"
        )

      for class <- ~w(rounded-md border border-input bg-transparent px-3 shadow-xs w-full) do
        assert class in textarea and class in input, "#{class} differs"
      end
    end

    test "the caller's class wins and is merged" do
      classes = classes(render_textarea(id: "bio", class: "min-h-32 text-center"), "textarea")

      assert "min-h-32" in classes
      refute "min-h-16" in classes
      assert "rounded-md" in classes
    end
  end

  describe "attributes" do
    test "id, name, value, rows, maxlength, placeholder and disabled" do
      html =
        render_textarea(
          id: "bio",
          name: "user[bio]",
          value: "Hello",
          rows: "4",
          maxlength: "120",
          placeholder: "About you",
          disabled: true
        )

      assert attr_of(html, "textarea", "id") == "bio"
      assert attr_of(html, "textarea", "name") == "user[bio]"
      assert attr_of(html, "textarea", "rows") == "4"
      assert attr_of(html, "textarea", "maxlength") == "120"
      assert attr_of(html, "textarea", "placeholder") == "About you"
      assert attr_of(html, "textarea", "disabled") == ""
      assert html =~ ~r{>\s*Hello</textarea>}
    end

    test "no disabled, name or text by default" do
      html = render_textarea(id: "bio")

      assert attr_of(html, "textarea", "disabled") == nil
      assert attr_of(html, "textarea", "name") == nil
      assert html =~ ~r{>\s*</textarea>}
    end

    test "a value that starts with a newline keeps it, as the form value does" do
      html = render_textarea(id: "bio", value: "\nsecond")
      assert html =~ "\n\nsecond"
    end

    test "aria-* and phx-* are spread" do
      html =
        render_textarea(id: "bio", "aria-label": "Bio", "phx-debounce": "300", required: true)

      assert attr_of(html, "textarea", "aria-label") == "Bio"
      assert attr_of(html, "textarea", "phx-debounce") == "300"
      assert attr_of(html, "textarea", "required") == ""
    end
  end

  describe "with a form field" do
    test "id, name and value come from the field" do
      assigns = %{form: user_form(%{"bio" => "Hi there"})}

      html =
        rendered_to_string(~H"""
        <Textarea.textarea field={@form[:bio]} />
        """)

      assert attr_of(html, "textarea", "id") == "user_bio"
      assert attr_of(html, "textarea", "name") == "user[bio]"
      assert html =~ "Hi there"
      assert attr_of(html, "textarea", "aria-invalid") == nil
    end

    test "a used field with an error is aria-invalid" do
      assigns = %{form: user_form(%{"bio" => ""}, bio: {"can't be blank", []})}

      html =
        rendered_to_string(~H"""
        <Textarea.textarea field={@form[:bio]} />
        """)

      assert attr_of(html, "textarea", "aria-invalid") == "true"
    end

    test "an unused field with an error is not aria-invalid" do
      untouched = user_form(%{"_unused_bio" => ""}, bio: {"can't be blank", []})
      no_params = user_form(%{}, bio: {"can't be blank", []})

      for {name, form} <- [untouched: untouched, no_params: no_params] do
        assigns = %{form: form}

        html =
          rendered_to_string(~H"""
          <Textarea.textarea field={@form[:bio]} />
          """)

        assert attr_of(html, "textarea", "aria-invalid") == nil, "#{name} showed an error"
      end
    end

    test "a used field with no errors is not aria-invalid" do
      assigns = %{form: user_form(%{"bio" => "ok"})}

      html =
        rendered_to_string(~H"""
        <Textarea.textarea field={@form[:bio]} />
        """)

      assert attr_of(html, "textarea", "aria-invalid") == nil
    end
  end

  describe "inside <.field>" do
    test "the label is for the textarea, and an error is announced through aria-describedby" do
      html = render_field_form(user_form(%{"bio" => ""}, bio: {"can't be blank", []}))

      assert attr_of(html, "label", "for") == "user_bio"
      assert attr_of(html, "textarea", "id") == "user_bio"
      assert attr_of(html, "textarea", "aria-invalid") == "true"
      assert attr_of(html, "textarea", "aria-describedby") == "user_bio-error"
      assert attr_of(html, "[role=alert]", "id") == "user_bio-error"
    end

    test "no error before the field is used" do
      html = render_field_form(user_form(%{"_unused_bio" => ""}, bio: {"can't be blank", []}))

      assert attr_of(html, "textarea", "aria-invalid") == nil
      assert attr_of(html, "textarea", "aria-describedby") == nil
      assert attr_of(html, "[role=alert]", "id") == nil
    end

    test "the description, then the error, are both named" do
      html =
        render_field_form(user_form(%{"bio" => ""}, bio: {"can't be blank", []}),
          description: "A few words."
        )

      assert attr_of(html, "textarea", "aria-describedby") ==
               "user_bio-description user_bio-error"
    end

    test "a disabled field disables the textarea" do
      html = render_field_form(user_form(%{}), disabled: true)
      assert attr_of(html, "textarea", "disabled") == ""
    end
  end

  describe "the examples" do
    alias MojaUI.Examples.Textarea.{Basic, Counter, Disabled, WithField}

    test "basic is English by default and Kiswahili on request" do
      en = with_locale("en", fn -> render_component(Basic, id: "example") end)
      sw = with_locale("sw", fn -> render_component(Basic, id: "example") end)

      assert attr_of(en, "#example-message", "placeholder") == "Type your message here."
      assert attr_of(sw, "#example-message", "placeholder") == "Andika ujumbe wako hapa."
      assert attr_of(en, ~s(label[for="example-message"]), "for") == "example-message"
    end

    test "with_field shows a description and an error, in both languages" do
      en = with_locale("en", fn -> render_component(WithField, id: "example") end)
      sw = with_locale("sw", fn -> render_component(WithField, id: "example") end)

      assert attr_of(en, "#example-reason", "aria-invalid") == "true"
      assert attr_of(en, "#example-bio", "aria-invalid") == nil
      assert attr_of(en, "#example-bio", "aria-describedby") == "example-bio-description"
      assert en =~ "Write at least a sentence."
      assert sw =~ "Andika angalau sentensi moja."
    end

    test "the counter counts what the form holds, with maxlength" do
      en = with_locale("en", fn -> render_component(Counter, id: "example") end)
      sw = with_locale("sw", fn -> render_component(Counter, id: "example") end)

      assert en =~ "0 of 120 characters"
      assert sw =~ "herufi 0 kati ya 120"
      assert attr_of(en, "textarea", "maxlength") == "120"
    end

    test "every example is Kiswahili on request" do
      for module <- [Basic, Counter, Disabled, WithField] do
        en = with_locale("en", fn -> render_component(module, id: "example") end)
        sw = with_locale("sw", fn -> render_component(module, id: "example") end)
        assert en != sw, "#{inspect(module)} did not change with the locale"
      end
    end
  end

  describe "looks" do
    test "the defaults add nothing, and there is no wrapper" do
      plain = render_textarea(id: "x")
      assert plain == render_textarea(id: "x", variant: "outline", resize: "auto")
      refute plain =~ "textarea-wrapper"
    end

    test "filled, underline, sizes and resize" do
      assert "bg-muted" in classes(render_textarea(id: "x", variant: "filled"), "textarea")
      assert "border-x-0" in classes(render_textarea(id: "x", variant: "underline"), "textarea")
      assert "min-h-20" in classes(render_textarea(id: "x", size: "lg"), "textarea")

      both = classes(render_textarea(id: "x", size: "lg", variant: "underline"), "textarea")
      assert "px-1" in both
      refute "px-4" in both
      assert "resize-none" in classes(render_textarea(id: "x", resize: "none"), "textarea")
    end
  end

  describe "counter" do
    test "counts characters, not bytes, against maxlength, and describes the textarea" do
      html =
        with_locale("en", fn ->
          render_textarea(
            id: "bio",
            value: "né\r\nw",
            maxlength: "80",
            counter: true,
            "aria-describedby": "help"
          )
        end)

      assert html =~ "4 / 80"
      assert html =~ "4 of 80 characters"
      assert attr_of(html, "textarea", "aria-describedby") == "help bio-count"
      assert attr_of(html, "textarea", "maxlength") == "80"
      assert attr_of(html, "[data-slot=textarea-count]", "data-near") == nil
    end

    test "in Kiswahili, and without a limit" do
      with_locale("sw", fn ->
        assert render_textarea(value: "abc", maxlength: 9, counter: true) =~
                 "herufi 3 kati ya 9"

        assert render_textarea(value: "abc", counter: true) =~ "Herufi 3"
      end)
    end

    test "stands out from nine tenths of the limit" do
      count = fn n ->
        [value: String.duplicate("a", n), maxlength: 10, counter: true]
        |> render_textarea()
        |> attr_of("[data-slot=textarea-count]", "data-near")
      end

      assert count.(8) == nil
      assert count.(9) == "true"
    end

    test "takes its count from the field, and keeps the field's name and id" do
      assigns = %{form: user_form(%{"bio" => "Hello"})}

      html =
        rendered_to_string(~H"""
        <Textarea.textarea field={@form[:bio]} counter maxlength="20" />
        """)

      assert html =~ "5 / 20"
      assert attr_of(html, "textarea", "name") == "user[bio]"
      assert attr_of(html, "textarea", "aria-describedby") == "user_bio-count"
    end
  end
end
