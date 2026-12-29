defmodule MojaUIDocs.Components.InputTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Input

  defp render_input(extra) do
    assigns = %{extra: extra}

    rendered_to_string(~H"""
    <Input.input {@extra} />
    """)
  end

  defp user_form(params, errors \\ []), do: to_form(params, as: "user", errors: errors)

  describe "the box" do
    test "is shadcn's input: h-9, rounded-md, bordered, with a shadow" do
      html = render_input(id: "name")
      classes = classes(html, "input")

      for class <- ~w(h-9 w-full min-w-0 rounded-md border border-input bg-transparent px-3 py-1
                      text-base shadow-xs md:text-sm dark:bg-input/30) do
        assert class in classes, "missing #{class}"
      end

      assert attr_of(html, "input", "data-slot") == "input"
      refute "h-8" in classes
    end

    test "carries the text-field focus recipe: an inset ring at full opacity" do
      classes = classes(render_input(id: "name"), "input")

      assert "outline-none" in classes
      assert "focus-visible:ring-[1.5px]" in classes
      assert "focus-visible:ring-inset" in classes
      assert "focus-visible:ring-ring" in classes
      refute Enum.any?(classes, &String.contains?(&1, "ring-ring/"))
      refute "focus-visible:ring-[3px]" in classes
      refute "focus-visible:border-ring" in classes
    end

    test "keeps shadcn's aria-invalid classes and adds a full-strength focused one" do
      classes = classes(render_input(id: "name"), "input")

      assert "aria-invalid:border-destructive" in classes
      assert "aria-invalid:ring-destructive/20" in classes
      assert "dark:aria-invalid:ring-destructive/40" in classes
      assert "aria-invalid:focus-visible:ring-destructive" in classes
    end

    test "uses the disabled, placeholder and file classes of the registry item" do
      classes = classes(render_input(id: "name"), "input")

      assert "disabled:opacity-50" in classes
      assert "disabled:cursor-not-allowed" in classes
      assert "disabled:pointer-events-none" in classes
      assert "placeholder:text-muted-foreground" in classes
      assert "file:h-7" in classes
      assert "file:text-sm" in classes
    end

    test "uses no physical direction utility, bare radius or palette colour" do
      classes = classes(render_input(id: "name"), "input")

      refute Enum.any?(
               classes,
               &String.match?(&1, ~r/^(ml|mr|pl|pr|left|right)-|^text-(left|right)$/)
             )

      refute "rounded" in classes
      refute Enum.any?(classes, &String.match?(&1, ~r/-(zinc|slate|gray|red|blue)-\d/))
    end
  end

  describe "size" do
    test "sm gives h-8 and a shorter file button, and no h-9" do
      classes = classes(render_input(id: "name", size: "sm"), "input")

      assert "h-8" in classes
      assert "file:h-6" in classes
      refute "h-9" in classes
      refute "file:h-7" in classes
    end

    test "an unknown size raises with the allowed values" do
      assert_raise ArgumentError,
                   ~r/invalid value "huge" for attribute size.*"default", "lg", "sm"/,
                   fn ->
                     render_input(id: "name", size: "huge")
                   end
    end
  end

  describe "attributes" do
    test "type, id, name, value and disabled" do
      html =
        render_input(
          id: "email",
          name: "user[email]",
          type: "email",
          value: "a@b.co",
          disabled: true
        )

      assert attr_of(html, "input", "type") == "email"
      assert attr_of(html, "input", "id") == "email"
      assert attr_of(html, "input", "name") == "user[email]"
      assert attr_of(html, "input", "value") == "a@b.co"
      assert attr_of(html, "input", "disabled") == ""
    end

    test "the default type is text, and there is no disabled attribute by default" do
      html = render_input(id: "x")

      assert attr_of(html, "input", "type") == "text"
      assert attr_of(html, "input", "disabled") == nil
      assert attr_of(html, "input", "name") == nil
      assert attr_of(html, "input", "value") == nil
    end

    test "every text-like type renders" do
      for type <- ~w(text email password number search tel url date time datetime-local file) do
        assert attr_of(render_input(id: "x", type: type), "input", "type") == type
      end
    end

    test "placeholder, autocomplete, aria-* and phx-* are spread" do
      html =
        render_input(
          id: "q",
          placeholder: "Search",
          autocomplete: "off",
          "aria-label": "Query",
          "phx-debounce": "300",
          required: true,
          min: "1"
        )

      assert attr_of(html, "input", "placeholder") == "Search"
      assert attr_of(html, "input", "autocomplete") == "off"
      assert attr_of(html, "input", "aria-label") == "Query"
      assert attr_of(html, "input", "phx-debounce") == "300"
      assert attr_of(html, "input", "required") == ""
      assert attr_of(html, "input", "min") == "1"
    end

    test "the caller's class wins and is merged" do
      classes = classes(render_input(id: "x", class: "h-12 w-40 text-center"), "input")

      assert "h-12" in classes
      refute "h-9" in classes
      assert "w-40" in classes
      refute "w-full" in classes
      assert "rounded-md" in classes
    end

    test "a file input is given no value" do
      assert attr_of(render_input(id: "f", type: "file", value: "x"), "input", "value") == nil
    end

    test "a date value is formatted as the browser expects" do
      html = render_input(id: "d", type: "date", value: ~D[2026-12-19])
      assert attr_of(html, "input", "value") == "2026-12-19"
    end
  end

  describe "with a form field" do
    test "id, name and value come from the field" do
      assigns = %{form: user_form(%{"email" => "a@b.co"})}

      html =
        rendered_to_string(~H"""
        <Input.input field={@form[:email]} type="email" />
        """)

      assert attr_of(html, "input", "id") == "user_email"
      assert attr_of(html, "input", "name") == "user[email]"
      assert attr_of(html, "input", "value") == "a@b.co"
      assert attr_of(html, "input", "aria-invalid") == nil
    end

    test "an explicit id wins over the field's" do
      assigns = %{form: user_form(%{})}

      html =
        rendered_to_string(~H"""
        <Input.input field={@form[:email]} id="mine" />
        """)

      assert attr_of(html, "input", "id") == "mine"
      assert attr_of(html, "input", "name") == "user[email]"
    end

    test "a used field with an error is aria-invalid" do
      assigns = %{form: user_form(%{"email" => "nope"}, email: {"has invalid format", []})}

      html =
        rendered_to_string(~H"""
        <Input.input field={@form[:email]} />
        """)

      assert attr_of(html, "input", "aria-invalid") == "true"
    end

    test "an unused field with an error is not aria-invalid" do
      untouched = user_form(%{"_unused_email" => ""}, email: {"can't be blank", []})
      no_params = user_form(%{}, email: {"can't be blank", []})

      for {name, form} <- [untouched: untouched, no_params: no_params] do
        assigns = %{form: form}

        html =
          rendered_to_string(~H"""
          <Input.input field={@form[:email]} />
          """)

        assert attr_of(html, "input", "aria-invalid") == nil, "#{name} showed an error"
      end
    end

    test "a used field with no errors is not aria-invalid" do
      assigns = %{form: user_form(%{"email" => "a@b.co"})}

      html =
        rendered_to_string(~H"""
        <Input.input field={@form[:email]} />
        """)

      assert attr_of(html, "input", "aria-invalid") == nil
    end
  end

  describe "the examples" do
    alias MojaUI.Examples.Input.{Basic, Disabled, Types}

    test "basic is English by default and Kiswahili on request" do
      with_locale("en", fn ->
        assert Basic.title() == "Input"
        html = render_component(Basic, id: "example")
        assert attr_of(html, "#example-email", "placeholder") == "name@example.com"
        assert html =~ "Email"
      end)

      with_locale("sw", fn ->
        assert Basic.title() == "Sehemu ya kuandika"
        html = render_component(Basic, id: "example")
        assert attr_of(html, "#example-email", "placeholder") == "jina@mfano.com"
        assert html =~ "Barua pepe"
        refute html =~ ">Email<"
      end)
    end

    test "basic puts a default and a small input side by side" do
      html = with_locale("en", fn -> render_component(Basic, id: "example") end)

      assert "h-9" in classes(html, "#example-email")
      assert "h-8" in classes(html, "#example-small")
    end

    test "types shows every type, each named by a label" do
      html = with_locale("en", fn -> render_component(Types, id: "example") end)

      for type <- ~w(text email password number search tel url date time file) do
        assert attr_of(html, "#example-#{type}", "type") == type
        assert attr_of(html, ~s(label[for="example-#{type}"]), "for") == "example-#{type}"
      end
    end

    test "disabled shows a disabled input, bare and in a dimmed group" do
      html = with_locale("sw", fn -> render_component(Disabled, id: "example") end)

      assert attr_of(html, "#example-bare", "disabled") == ""
      assert attr_of(html, "#example-bare", "aria-label") == "Barua pepe"
      assert attr_of(html, "#example-labelled", "disabled") == ""
      assert attr_of(html, ".group", "data-disabled") == "true"
    end
  end

  describe "looks" do
    test "outline is the default and adds nothing" do
      assert render_input(id: "x") == render_input(id: "x", variant: "outline")
    end

    test "filled is a grey ground, underline one line in a colour that shows" do
      filled = classes(render_input(id: "x", variant: "filled"), "input")
      assert "bg-muted" in filled
      assert "border-transparent" in filled
      refute "bg-transparent" in filled
      refute "border-input" in filled

      underline = classes(render_input(id: "x", variant: "underline"), "input")
      assert "border-x-0" in underline
      assert "border-t-0" in underline
      assert "border-muted-foreground" in underline
      refute "shadow-xs" in underline
    end

    test "size lg is larger, and an unknown variant raises" do
      large = classes(render_input(id: "x", size: "lg"), "input")
      assert "h-10" in large
      refute "h-9" in large

      assert_raise ArgumentError, ~r/invalid value "loud" for attribute variant/, fn ->
        render_input(id: "x", variant: "loud")
      end
    end
  end
end
