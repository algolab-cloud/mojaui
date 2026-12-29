defmodule MojaUIDocs.Components.NumberInputTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.NumberInput

  defp render_number(extra) do
    assigns = %{extra: Map.new(extra)}

    rendered_to_string(~H"""
    <NumberInput.number_input id="qty" {@extra} />
    """)
  end

  defp user_form(params, errors \\ []), do: to_form(params, as: "order", errors: errors)

  test "needs an id or a field" do
    assigns = %{}

    assert_raise ArgumentError, ~r/needs an `id` \(or a `field`\)/, fn ->
      rendered_to_string(~H"""
      <NumberInput.number_input name="quantity" />
      """)
    end
  end

  describe "the box" do
    test "is the box of input: h-9, rounded-md, a 1 px border, a shadow" do
      classes = classes(render_number([]), "#qty-root")

      for class <- ~w(h-9 w-full min-w-0 flex items-center rounded-md border border-input
                      bg-transparent shadow-xs dark:bg-input/30 overflow-hidden) do
        assert class in classes, "missing #{class}"
      end

      refute "h-8" in classes
    end

    test "size sm is h-8, with narrower buttons" do
      html = render_number(size: "sm")

      assert "h-8" in classes(html, "#qty-root")
      refute "h-9" in classes(html, "#qty-root")
      assert "w-8" in classes(html, ~s([data-number-step="1"]))
      assert "w-9" in classes(render_number([]), ~s([data-number-step="1"]))
    end

    test "an unknown size raises with the allowed values" do
      assert_raise ArgumentError,
                   ~r/invalid value "huge" for attribute size.*"default", "lg", "sm"/,
                   fn ->
                     render_number(size: "huge")
                   end
    end

    test "the focus ring goes round the whole box: inset, full strength, never ring-ring/50" do
      classes = classes(render_number([]), "#qty-root")

      assert "has-[input:focus-visible]:ring-[1.5px]" in classes
      assert "has-[input:focus-visible]:ring-inset" in classes
      assert "has-[input:focus-visible]:ring-ring" in classes
      refute Enum.any?(classes, &String.contains?(&1, "ring-ring/"))
      refute "ring-[3px]" in classes
    end

    test "keeps shadcn's invalid colours, and dims the box when disabled" do
      classes = classes(render_number([]), "#qty-root")

      assert "has-[input[aria-invalid=true]]:border-destructive" in classes
      assert "has-[input[aria-invalid=true]]:ring-destructive/20" in classes
      assert "dark:has-[input[aria-invalid=true]]:ring-destructive/40" in classes
      assert "data-[disabled=true]:opacity-50" in classes
    end

    test "uses no physical direction utility, bare radius or palette colour" do
      html = render_number([])

      for selector <- ["#qty-root", "input", ~s([data-number-step="1"])] do
        classes = classes(html, selector)

        refute Enum.any?(
                 classes,
                 &String.match?(
                   &1,
                   ~r/^(ml|mr|pl|pr|left|right)-|^(border|rounded)-[lr]\b|^text-(left|right)$/
                 )
               )

        refute "rounded" in classes
      end
    end

    test "the caller's class is merged into the box" do
      classes = classes(render_number(class: "max-w-xs"), "#qty-root")

      assert "max-w-xs" in classes
      assert "rounded-md" in classes
    end
  end

  describe "the input" do
    test "is a text input that reads as a spin button, with a decimal keypad" do
      html = render_number(name: "quantity", value: 4, min: 1, max: 10)

      assert attr_of(html, "input", "type") == "text"
      assert attr_of(html, "input", "id") == "qty"
      assert attr_of(html, "input", "name") == "quantity"
      assert attr_of(html, "input", "value") == "4"
      assert attr_of(html, "input", "inputmode") == "decimal"
      assert attr_of(html, "input", "role") == "spinbutton"
      assert attr_of(html, "input", "aria-valuemin") == "1"
      assert attr_of(html, "input", "aria-valuemax") == "10"
      assert attr_of(html, "input", "aria-valuenow") == "4"
    end

    test "has no value attributes for what is not given" do
      html = render_number([])

      assert attr_of(html, "input", "value") == ""
      assert attr_of(html, "input", "aria-valuemin") == nil
      assert attr_of(html, "input", "aria-valuemax") == nil
      assert attr_of(html, "input", "aria-valuenow") == nil
      assert attr_of(html, "input", "name") == nil
    end

    test "a decimal, a Decimal-like string and a number are all shown as written" do
      assert attr_of(render_number(value: 2.5), "input", "value") == "2.5"
      assert attr_of(render_number(value: "7.25"), "input", "value") == "7.25"
      assert attr_of(render_number(value: 0), "input", "value") == "0"
    end

    test "disabled, placeholder, required and aria-* go on the input" do
      html =
        render_number(
          disabled: true,
          placeholder: "0",
          required: true,
          "aria-describedby": "hint"
        )

      assert attr_of(html, "input", "disabled") == ""
      assert attr_of(html, "input", "placeholder") == "0"
      assert attr_of(html, "input", "required") == ""
      assert attr_of(html, "input", "aria-describedby") == "hint"
      assert attr_of(html, "#qty-root", "data-disabled") == "true"
    end
  end

  describe "the buttons" do
    test "a lower one and a raise one, named in English" do
      with_locale("en", fn ->
        html = render_number([])

        assert attr_of(html, ~s([data-number-step="-1"]), "aria-label") == "Decrease"
        assert attr_of(html, ~s([data-number-step="1"]), "aria-label") == "Increase"
      end)
    end

    test "and in Kiswahili" do
      with_locale("sw", fn ->
        html = render_number([])

        assert attr_of(html, ~s([data-number-step="-1"]), "aria-label") == "Punguza"
        assert attr_of(html, ~s([data-number-step="1"]), "aria-label") == "Ongeza"
      end)
    end

    test "the labels can be given" do
      html = render_number(decrease_label: "Less", increase_label: "More")

      assert attr_of(html, ~s([data-number-step="-1"]), "aria-label") == "Less"
      assert attr_of(html, ~s([data-number-step="1"]), "aria-label") == "More"
    end

    test "are buttons that never submit a form, are out of the tab order, and control the input" do
      html = render_number([])

      for step <- ["-1", "1"] do
        selector = ~s([data-number-step="#{step}"])
        assert attr_of(html, selector, "type") == "button"
        assert attr_of(html, selector, "tabindex") == "-1"
        assert attr_of(html, selector, "aria-controls") == "qty"
        assert attr_of(html, selector <> " svg", "aria-hidden") == "true"
      end
    end

    test "draw Lucide's minus and plus, the minus first" do
      html = render_number([])
      doc = LazyHTML.from_fragment(html)

      steps =
        doc
        |> LazyHTML.query("[data-number-step]")
        |> Enum.map(&(&1 |> LazyHTML.attribute("data-number-step") |> List.first()))

      assert steps == ["-1", "1"]
      assert html =~ ~s(d="M5 12h14")
      assert html =~ ~s(d="M12 5v14")
    end

    test "the lower one is disabled at min, the raise one at max" do
      at_min = render_number(value: 0, min: 0, max: 5)
      at_max = render_number(value: 5, min: 0, max: 5)
      between = render_number(value: 3, min: 0, max: 5)

      assert attr_of(at_min, ~s([data-number-step="-1"]), "disabled") == ""
      assert attr_of(at_min, ~s([data-number-step="1"]), "disabled") == nil
      assert attr_of(at_max, ~s([data-number-step="1"]), "disabled") == ""
      assert attr_of(at_max, ~s([data-number-step="-1"]), "disabled") == nil
      assert attr_of(between, ~s([data-number-step="-1"]), "disabled") == nil
      assert attr_of(between, ~s([data-number-step="1"]), "disabled") == nil
    end

    test "an empty value leaves both enabled, and a disabled field disables both" do
      empty = render_number(min: 0, max: 5)
      off = render_number(value: 3, disabled: true)

      assert attr_of(empty, ~s([data-number-step="-1"]), "disabled") == nil
      assert attr_of(empty, ~s([data-number-step="1"]), "disabled") == nil
      assert attr_of(off, ~s([data-number-step="-1"]), "disabled") == ""
      assert attr_of(off, ~s([data-number-step="1"]), "disabled") == ""
    end
  end

  describe "the hook" do
    test "is colocated: the root names it with a dot-suffixed name, never a global one" do
      html = render_number([])

      assert attr_of(html, "#qty-root", "phx-hook") =~ ~r/\.NumberInput$/
      refute attr_of(html, "#qty-root", "phx-hook") =~ "Hooks."
    end

    test "min, max, step and the server's value are on the root" do
      html = render_number(value: 7, min: 0, max: 10, step: 0.5)

      assert attr_of(html, "#qty-root", "data-min") == "0"
      assert attr_of(html, "#qty-root", "data-max") == "10"
      assert attr_of(html, "#qty-root", "data-step") == "0.5"
      assert attr_of(html, "#qty-root", "data-moja-value") == "7"
    end

    test "the step is 1 by default, and min and max are left out when there are none" do
      html = render_number([])

      assert attr_of(html, "#qty-root", "data-step") == "1"
      assert attr_of(html, "#qty-root", "data-min") == nil
      assert attr_of(html, "#qty-root", "data-max") == nil
    end

    test "a number given as text is read as a number" do
      html = render_number(value: "5", min: "0", max: "5")

      assert attr_of(html, "#qty-root", "data-max") == "5"
      assert attr_of(html, ~s([data-number-step="1"]), "disabled") == ""
    end
  end

  describe "with a form field" do
    test "id, name and value come from the field" do
      assigns = %{form: user_form(%{"quantity" => "3"})}

      html =
        rendered_to_string(~H"""
        <NumberInput.number_input field={@form[:quantity]} />
        """)

      assert attr_of(html, "input", "id") == "order_quantity"
      assert attr_of(html, "input", "name") == "order[quantity]"
      assert attr_of(html, "input", "value") == "3"
      assert attr_of(html, "input", "aria-invalid") == nil
    end

    test "a used field with an error is aria-invalid" do
      assigns = %{form: user_form(%{"quantity" => ""}, quantity: {"can't be blank", []})}

      html =
        rendered_to_string(~H"""
        <NumberInput.number_input field={@form[:quantity]} />
        """)

      assert attr_of(html, "input", "aria-invalid") == "true"
    end

    test "an unused field with an error shows no error" do
      assigns = %{form: user_form(%{}, quantity: {"can't be blank", []})}

      html =
        rendered_to_string(~H"""
        <NumberInput.number_input field={@form[:quantity]} />
        """)

      assert attr_of(html, "input", "aria-invalid") == nil
    end

    test "inside a field, the label, the description and the error are wired to the input" do
      import MojaUI.Components.Field

      assigns = %{form: user_form(%{"quantity" => ""}, quantity: {"can't be blank", []})}

      html =
        rendered_to_string(~H"""
        <.field :let={c} field={@form[:quantity]} label="Quantity" description="One to ten">
          <NumberInput.number_input {c} min={1} max={10} />
        </.field>
        """)

      assert attr_of(html, ~s(label[for="order_quantity"]), "for") == "order_quantity"

      assert attr_of(html, "input", "aria-describedby") ==
               "order_quantity-description order_quantity-error"

      assert attr_of(html, "input", "aria-invalid") == "true"
    end
  end

  describe "the examples" do
    alias MojaUI.Examples.NumberInput.{Basic, Decimal, Form, MinMax, ServerValue}

    test "basic is English by default and Kiswahili on request" do
      with_locale("en", fn ->
        assert Basic.title() == "Number input"
        html = render_component(Basic, id: "example")
        assert html =~ "Quantity"

        assert attr_of(html, ~s(#example-quantity-root [data-number-step="1"]), "aria-label") ==
                 "Increase"
      end)

      with_locale("sw", fn ->
        assert Basic.title() == "Sehemu ya namba"
        html = render_component(Basic, id: "example")
        assert html =~ "Idadi"

        assert attr_of(html, ~s(#example-quantity-root [data-number-step="1"]), "aria-label") ==
                 "Ongeza"
      end)
    end

    test "basic puts a number input beside an input, both h-9" do
      html = with_locale("en", fn -> render_component(Basic, id: "example") end)

      assert "h-9" in classes(html, "#example-quantity-root")
      assert "h-9" in classes(html, "#example-name")
      assert "h-8" in classes(html, "#example-small-root")
    end

    test "min_max shows a value mid-range and one at its limit" do
      html = with_locale("en", fn -> render_component(MinMax, id: "example") end)

      assert attr_of(html, "#example-guests", "aria-valuenow") == "5"
      assert attr_of(html, ~s(#example-guests-root [data-number-step="-1"]), "disabled") == nil
      assert attr_of(html, ~s(#example-rooms-root [data-number-step="-1"]), "disabled") == ""
    end

    test "decimal steps by half" do
      html = with_locale("en", fn -> render_component(Decimal, id: "example") end)

      assert attr_of(html, "#example-rating-root", "data-step") == "0.5"
      assert attr_of(html, "#example-rating", "value") == "2.5"
    end

    test "form starts with a value and no error" do
      html = with_locale("en", fn -> render_component(Form, id: "example") end)

      assert attr_of(html, "#order_quantity", "value") == "2"
      assert attr_of(html, "#order_quantity", "aria-invalid") == nil
      assert attr_of(html, "#order_quantity", "aria-describedby") == "order_quantity-description"
    end

    test "server value is empty to begin with, and Kiswahili on request" do
      html = with_locale("sw", fn -> render_component(ServerValue, id: "example") end)

      assert html =~ "Weka 7"
      assert attr_of(html, "#example-quantity-root", "data-moja-value") == ""
    end
  end

  describe "looks" do
    test "outline is the default and adds nothing" do
      assert render_number([]) == render_number(variant: "outline")
    end

    test "filled is a grey ground, underline one line in a colour that shows" do
      filled = classes(render_number(variant: "filled"), "#qty-root")
      assert "bg-muted" in filled
      assert "border-transparent" in filled
      refute "bg-transparent" in filled
      refute "border-input" in filled

      underline = classes(render_number(variant: "underline"), "#qty-root")
      assert "border-x-0" in underline
      assert "border-t-0" in underline
      assert "border-muted-foreground" in underline
      refute "shadow-xs" in underline
    end

    test "size lg is larger, and an unknown variant raises" do
      large = classes(render_number(size: "lg"), "#qty-root")
      assert "h-10" in large
      refute "h-9" in large

      assert_raise ArgumentError, ~r/invalid value "loud" for attribute variant/, fn ->
        render_number(variant: "loud")
      end
    end
  end

  describe "controls and movement" do
    test "end puts both buttons after the number, none hides them" do
      html = render_number(controls: "end")
      assert "order-1" in classes(html, ~s([data-number-step="-1"]))
      assert "order-2" in classes(html, ~s([data-number-step="1"]))
      assert "text-start" in classes(html, "input")

      html = render_number(controls: "none")

      for step <- ~w(-1 1) do
        classes = classes(html, ~s([data-number-step="#{step}"]))
        assert "hidden" in classes
        refute "inline-flex" in classes
      end
    end

    test "the number moves only when asked, for a length from the theme" do
      assert attr_of(render_number([]), "#qty-root", "data-animate") == nil
      refute "duration-(--motion-fast)" in classes(render_number([]), "input")

      html = render_number(animate: true)
      assert attr_of(html, "#qty-root", "data-animate") == ""
      assert "duration-(--motion-fast)" in classes(html, "input")
    end
  end
end
