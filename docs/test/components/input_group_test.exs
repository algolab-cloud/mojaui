defmodule MojaUIDocs.Components.InputGroupTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.{Field, Icon, InputGroup}

  defp user_form(params, errors \\ []), do: to_form(params, as: "user", errors: errors)

  defp render_group(extra \\ []) do
    assigns = %{extra: extra}

    rendered_to_string(~H"""
    <InputGroup.input_group {@extra}>
      <InputGroup.input_group_addon>
        <Icon.icon name="search" />
      </InputGroup.input_group_addon>
      <InputGroup.input_group_input id="q" name="q" aria-label="Search" />
      <InputGroup.input_group_addon align="inline-end">
        <InputGroup.input_group_button size="sm">Go</InputGroup.input_group_button>
      </InputGroup.input_group_addon>
    </InputGroup.input_group>
    """)
  end

  defp render_field_form(form, extra \\ []) do
    assigns = %{form: form, extra: extra}

    rendered_to_string(~H"""
    <Field.field :let={c} field={@form[:site]} label="Site" {@extra}>
      <InputGroup.input_group>
        <InputGroup.input_group_addon>
          <InputGroup.input_group_text>https://</InputGroup.input_group_text>
        </InputGroup.input_group_addon>
        <InputGroup.input_group_input {c} />
      </InputGroup.input_group>
    </Field.field>
    """)
  end

  describe "the group" do
    test "is shadcn's input group: a role=group box, h-9, rounded-md, bordered, with a shadow" do
      html = render_group()
      classes = classes(html, "[data-slot=input-group]")

      for class <- ~w(group/input-group relative flex w-full items-center rounded-md border
                      border-input shadow-xs h-9 min-w-0 has-[>textarea]:h-auto
                      dark:bg-input/30) do
        assert class in classes, "missing #{class}"
      end

      assert attr_of(html, "[data-slot=input-group]", "role") == "group"
    end

    test "it is the same box as an input: same height, width, border and radius classes" do
      assigns = %{}

      input =
        classes(
          rendered_to_string(~H"""
          <MojaUI.Components.Input.input id="x" />
          """),
          "input"
        )

      group = classes(render_group(), "[data-slot=input-group]")

      for class <-
            ~w(h-9 w-full min-w-0 rounded-md border border-input shadow-xs dark:bg-input/30) do
        assert class in input and class in group, "#{class} differs"
      end
    end

    test "carries the text-field focus recipe on the group: an inset ring at full opacity" do
      classes = classes(render_group(), "[data-slot=input-group]")

      assert "outline-none" in classes
      assert "has-[>input:focus-visible,>textarea:focus-visible]:ring-[1.5px]" in classes
      assert "has-[>input:focus-visible,>textarea:focus-visible]:ring-inset" in classes
      assert "has-[>input:focus-visible,>textarea:focus-visible]:ring-ring" in classes
      refute Enum.any?(classes, &String.contains?(&1, "ring-ring/"))
      refute Enum.any?(classes, &String.contains?(&1, "ring-[3px]"))
    end

    test "shows the destructive border while a field inside is aria-invalid" do
      classes = classes(render_group(), "[data-slot=input-group]")

      assert "has-[[data-slot][aria-invalid=true]]:border-destructive" in classes
      assert "has-[[data-slot][aria-invalid=true]]:ring-destructive/20" in classes
      assert "dark:has-[[data-slot][aria-invalid=true]]:ring-destructive/40" in classes
      assert "has-[[data-slot][aria-invalid=true]:focus-visible]:ring-destructive" in classes
    end

    test "uses logical utilities, no physical direction ones" do
      html = render_group()

      all =
        classes(html, "[data-slot=input-group]") ++ classes(html, "[data-slot=input-group-addon]")

      refute Enum.any?(all, &Regex.match?(~r/(^|:)(pl|pr|ml|mr)-/, &1))

      assert "has-[>[data-align=inline-start]]:[&>input]:ps-2" in classes(
               html,
               "[data-slot=input-group]"
             )

      assert "has-[>[data-align=inline-end]]:[&>input]:pe-2" in classes(
               html,
               "[data-slot=input-group]"
             )
    end

    test "disabled dims the addons through data-disabled" do
      assert attr_of(render_group(disabled: true), "[data-slot=input-group]", "data-disabled") ==
               "true"

      assert attr_of(render_group(), "[data-slot=input-group]", "data-disabled") == nil
    end

    test "the caller's class and aria-label are merged and spread" do
      html = render_group(class: "h-12", "aria-label": "Search box")

      assert "h-12" in classes(html, "[data-slot=input-group]")
      refute "h-9" in classes(html, "[data-slot=input-group]")
      assert attr_of(html, "[data-slot=input-group]", "aria-label") == "Search box"
    end
  end

  describe "addons" do
    defp render_addon(align) do
      assigns = %{align: align}

      rendered_to_string(~H"""
      <InputGroup.input_group_addon align={@align}>x</InputGroup.input_group_addon>
      """)
    end

    test "each alignment has shadcn's classes, with logical padding" do
      start = classes(render_addon("inline-start"), "[data-slot=input-group-addon]")
      assert "order-first" in start and "ps-3" in start
      assert "has-[>button]:-ms-[0.45rem]" in start

      end_ = classes(render_addon("inline-end"), "[data-slot=input-group-addon]")
      assert "order-last" in end_ and "pe-3" in end_
      assert "has-[>button]:-me-[0.45rem]" in end_

      block_start = classes(render_addon("block-start"), "[data-slot=input-group-addon]")
      assert "order-first" in block_start and "w-full" in block_start and "pt-3" in block_start

      block_end = classes(render_addon("block-end"), "[data-slot=input-group-addon]")
      assert "order-last" in block_end and "w-full" in block_end and "pb-3" in block_end
    end

    test "the addon is a group, carries data-align, and defaults to inline-start" do
      html = render_addon("inline-end")

      assert attr_of(html, "[data-slot=input-group-addon]", "role") == "group"
      assert attr_of(html, "[data-slot=input-group-addon]", "data-align") == "inline-end"

      assigns = %{}

      default =
        rendered_to_string(~H"""
        <InputGroup.input_group_addon>x</InputGroup.input_group_addon>
        """)

      assert attr_of(default, "[data-slot=input-group-addon]", "data-align") == "inline-start"
    end

    test "an unknown alignment raises with the allowed values" do
      assert_raise ArgumentError, ~r/invalid value "middle" for attribute align/, fn ->
        render_addon("middle")
      end
    end

    test "the shared addon classes are shadcn's" do
      classes = classes(render_addon("inline-start"), "[data-slot=input-group-addon]")

      for class <- ~w(flex h-auto cursor-text items-center justify-center gap-2 py-1.5 text-sm
                      font-medium text-muted-foreground select-none) do
        assert class in classes, "missing #{class}"
      end
    end
  end

  describe "button and text" do
    test "a button is a ghost xs button by default, with the group button size classes" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <InputGroup.input_group_button>Go</InputGroup.input_group_button>
        """)

      classes = classes(html, "button")
      assert attr_of(html, "button", "type") == "button"
      assert attr_of(html, "button", "data-variant") == "ghost"
      assert attr_of(html, "button", "data-size") == "xs"
      assert "h-6" in classes
      assert "rounded-xs" in classes
      assert "shadow-none" in classes
      assert "hover:bg-accent" in classes
    end

    test "each size has its classes, and the icon sizes need a label" do
      for {size, expected} <- [{"sm", "h-8"}, {"icon-xs", "size-6"}, {"icon-sm", "size-8"}] do
        assigns = %{size: size}

        html =
          rendered_to_string(~H"""
          <InputGroup.input_group_button size={@size} label="Copy">x</InputGroup.input_group_button>
          """)

        assert expected in classes(html, "button"), "#{size} lacks #{expected}"
        assert attr_of(html, "button", "aria-label") == "Copy"
      end

      assigns = %{}

      assert_raise ArgumentError, ~r/label/, fn ->
        rendered_to_string(~H"""
        <InputGroup.input_group_button size="icon-xs">x</InputGroup.input_group_button>
        """)
      end
    end

    test "an unknown button size raises" do
      assigns = %{}

      assert_raise ArgumentError, ~r/invalid value "lg" for attribute size/, fn ->
        rendered_to_string(~H"""
        <InputGroup.input_group_button size="lg">x</InputGroup.input_group_button>
        """)
      end
    end

    test "a disabled button is disabled, and phx-click is spread" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <InputGroup.input_group_button disabled phx-click="go">Go</InputGroup.input_group_button>
        """)

      assert attr_of(html, "button", "disabled") == ""
      assert attr_of(html, "button", "phx-click") == "go"
    end

    test "text is muted, small, and sizes its icons" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <InputGroup.input_group_text>https://</InputGroup.input_group_text>
        """)

      assert "text-muted-foreground" in classes(html, "span")
      assert "text-sm" in classes(html, "span")
      assert html =~ "https://"
    end
  end

  describe "the field inside" do
    test "an input has no border, radius or shadow of its own, and no ring of its own" do
      html = render_group()
      classes = classes(html, "input")

      for class <- ~w(flex-1 rounded-none border-0 bg-transparent shadow-none focus-visible:ring-0
                      dark:bg-transparent) do
        assert class in classes, "missing #{class}"
      end

      refute "rounded-md" in classes
      refute "shadow-xs" in classes
      assert attr_of(html, "input", "id") == "q"
      assert attr_of(html, "input", "name") == "q"
      assert attr_of(html, "input", "aria-label") == "Search"
    end

    test "a textarea is flex-1, unresizable, and without a border" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <InputGroup.input_group>
          <InputGroup.input_group_textarea id="m" rows="3" aria-label="Message" />
        </InputGroup.input_group>
        """)

      classes = classes(html, "textarea")

      for class <- ~w(flex-1 resize-none rounded-none border-0 bg-transparent py-3 shadow-none
                      focus-visible:ring-0) do
        assert class in classes, "missing #{class}"
      end

      assert attr_of(html, "textarea", "rows") == "3"
    end

    test "the input keeps its type, value and the caller's class" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <InputGroup.input_group_input id="e" type="email" value="a@b.co" class="text-center" />
        """)

      assert attr_of(html, "input", "type") == "email"
      assert attr_of(html, "input", "value") == "a@b.co"
      assert "text-center" in classes(html, "input")
    end
  end

  describe "with a form field" do
    test "id, name and value come from the field, for an input and for a textarea" do
      assigns = %{form: user_form(%{"site" => "example.com", "bio" => "Hi"})}

      html =
        rendered_to_string(~H"""
        <InputGroup.input_group>
          <InputGroup.input_group_input field={@form[:site]} />
        </InputGroup.input_group>
        <InputGroup.input_group>
          <InputGroup.input_group_textarea field={@form[:bio]} />
        </InputGroup.input_group>
        """)

      assert attr_of(html, "input", "id") == "user_site"
      assert attr_of(html, "input", "name") == "user[site]"
      assert attr_of(html, "input", "value") == "example.com"
      assert attr_of(html, "textarea", "name") == "user[bio]"
      assert html =~ "Hi"
    end

    test "a used field with an error is aria-invalid" do
      assigns = %{form: user_form(%{"site" => ""}, site: {"can't be blank", []})}

      html =
        rendered_to_string(~H"""
        <InputGroup.input_group>
          <InputGroup.input_group_input field={@form[:site]} />
        </InputGroup.input_group>
        """)

      assert attr_of(html, "input", "aria-invalid") == "true"
    end

    test "an unused field with an error is not aria-invalid" do
      untouched = user_form(%{"_unused_site" => ""}, site: {"can't be blank", []})
      no_params = user_form(%{}, site: {"can't be blank", []})

      for {name, form} <- [untouched: untouched, no_params: no_params] do
        assigns = %{form: form}

        html =
          rendered_to_string(~H"""
          <InputGroup.input_group>
            <InputGroup.input_group_input field={@form[:site]} />
          </InputGroup.input_group>
          """)

        assert attr_of(html, "input", "aria-invalid") == nil, "#{name} showed an error"
      end
    end

    test "a used field with no errors is not aria-invalid" do
      assigns = %{form: user_form(%{"site" => "a.co"})}

      html =
        rendered_to_string(~H"""
        <InputGroup.input_group>
          <InputGroup.input_group_input field={@form[:site]} />
        </InputGroup.input_group>
        """)

      assert attr_of(html, "input", "aria-invalid") == nil
    end
  end

  describe "inside <.field>" do
    test "the label is for the input, and an error is announced through aria-describedby" do
      html = render_field_form(user_form(%{"site" => ""}, site: {"can't be blank", []}))

      assert attr_of(html, "label", "for") == "user_site"
      assert attr_of(html, "input", "id") == "user_site"
      assert attr_of(html, "input", "aria-invalid") == "true"
      assert attr_of(html, "input", "aria-describedby") == "user_site-error"
      assert attr_of(html, "[role=alert]", "id") == "user_site-error"
    end

    test "no error before the field is used" do
      html = render_field_form(user_form(%{"_unused_site" => ""}, site: {"can't be blank", []}))

      assert attr_of(html, "input", "aria-invalid") == nil
      assert attr_of(html, "input", "aria-describedby") == nil
      assert attr_of(html, "[role=alert]", "id") == nil
    end

    test "a description is named by aria-describedby, and a disabled field disables the input" do
      html =
        render_field_form(user_form(%{"site" => "a.co"}),
          description: "No scheme.",
          disabled: true
        )

      assert attr_of(html, "input", "aria-describedby") == "user_site-description"
      assert attr_of(html, "input", "disabled") == ""
    end
  end

  describe "the examples" do
    alias MojaUI.Examples.InputGroup.{Addons, Basic, Disabled, WithField}

    test "basic is English by default and Kiswahili on request" do
      en = with_locale("en", fn -> render_component(Basic, id: "example") end)
      sw = with_locale("sw", fn -> render_component(Basic, id: "example") end)

      assert attr_of(en, "#example-search", "placeholder") == "Search…"
      assert attr_of(sw, "#example-search", "placeholder") == "Tafuta…"
      assert en =~ "12 results"
      assert sw =~ "matokeo 12"
    end

    test "addons has an icon, a button, text and a block addon around a textarea" do
      html = with_locale("en", fn -> render_component(Addons, id: "example") end)

      assert attr_of(html, "button[aria-label='Copy the link']", "type") == "button"
      assert attr_of(html, "[data-align=block-end]", "data-slot") == "input-group-addon"
      assert attr_of(html, "textarea", "id") == "example-message"
      assert html =~ "0 of 200"
    end

    test "with_field has an input and a group in one column, and the error on the group's input" do
      en = with_locale("en", fn -> render_component(WithField, id: "example") end)
      sw = with_locale("sw", fn -> render_component(WithField, id: "example") end)

      assert attr_of(en, "input#example-name", "id") == "example-name"
      assert attr_of(en, "input#example-handle", "aria-invalid") == "true"
      assert attr_of(en, "input#example-site", "aria-describedby") == "example-site-description"
      assert en =~ "That address is taken."
      assert sw =~ "Anwani hiyo imechukuliwa."
    end

    test "every example is Kiswahili on request" do
      for module <- [Addons, Basic, Disabled, WithField] do
        en = with_locale("en", fn -> render_component(module, id: "example") end)
        sw = with_locale("sw", fn -> render_component(module, id: "example") end)
        assert en != sw, "#{inspect(module)} did not change with the locale"
      end
    end
  end
end
