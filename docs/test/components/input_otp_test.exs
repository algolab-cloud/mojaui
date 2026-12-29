defmodule MojaUIDocs.Components.InputOtpTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.InputOtp

  defp render_otp(extra) do
    assigns = %{extra: Map.new(extra)}

    rendered_to_string(~H"""
    <InputOtp.input_otp id="code" {@extra} />
    """)
  end

  defp user_form(params, errors \\ []), do: to_form(params, as: "user", errors: errors)

  defp slots(html) do
    html |> LazyHTML.from_fragment() |> LazyHTML.query("[data-otp-slot]") |> Enum.to_list()
  end

  test "needs an id or a field" do
    assigns = %{}

    assert_raise ArgumentError, ~r/needs an `id` \(or a `field`\)/, fn ->
      rendered_to_string(~H"""
      <InputOtp.input_otp name="code" />
      """)
    end
  end

  describe "the input" do
    test "is one real, invisible text input that carries the value" do
      html = render_otp(name: "code", value: "123")

      assert attr_of(html, "input", "id") == "code"
      assert attr_of(html, "input", "type") == "text"
      assert attr_of(html, "input", "name") == "code"
      assert attr_of(html, "input", "value") == "123"
      assert attr_of(html, "input", "maxlength") == "6"
      assert "opacity-0" in classes(html, "input")
      assert "absolute" in classes(html, "input")
      assert "inset-0" in classes(html, "input")
      assert length(LazyHTML.query(LazyHTML.from_fragment(html), "input") |> Enum.to_list()) == 1
    end

    test "asks for a one-time code, a numeric keypad and a digit pattern by default" do
      html = render_otp([])

      assert attr_of(html, "input", "autocomplete") == "one-time-code"
      assert attr_of(html, "input", "inputmode") == "numeric"
      assert attr_of(html, "input", "pattern") == "[0-9]*"
      assert attr_of(html, "#code-root", "data-pattern") == "digits"
    end

    test "alphanumeric changes the keypad, the pattern and what the hook allows" do
      html = render_otp(pattern: "alphanumeric")

      assert attr_of(html, "input", "inputmode") == "text"
      assert attr_of(html, "input", "pattern") == "[a-zA-Z0-9]*"
      assert attr_of(html, "#code-root", "data-pattern") == "alphanumeric"
    end

    test "an unknown pattern raises with the allowed values" do
      assert_raise ArgumentError,
                   ~r/invalid value "hex" for attribute pattern.*"digits", "alphanumeric"/,
                   fn ->
                     render_otp(pattern: "hex")
                   end
    end

    test "disabled, label and rest are on the input" do
      html = render_otp(disabled: true, label: "Code", "aria-describedby": "hint", required: true)

      assert attr_of(html, "input", "disabled") == ""
      assert attr_of(html, "input", "aria-label") == "Code"
      assert attr_of(html, "input", "aria-describedby") == "hint"
      assert attr_of(html, "input", "required") == ""
      assert "has-disabled:opacity-50" in classes(html, "#code-root")
    end

    test "has no aria-label unless one is given, so a label for it names it" do
      assert attr_of(render_otp([]), "input", "aria-label") == nil
    end
  end

  describe "the slots" do
    test "six slots by default, each shadcn's box: h-9 w-9, joined borders, rounded ends" do
      html = render_otp([])
      assert length(slots(html)) == 6

      classes = classes(html, "[data-otp-slot]")

      for class <- ~w(h-9 w-9 border-y border-e border-input shadow-xs text-sm
                      first:rounded-s-md first:border-s last:rounded-e-md dark:bg-input/30) do
        assert class in classes, "missing #{class}"
      end
    end

    test "the slots are hidden from assistive technology, and a patch leaves them alone" do
      html = render_otp([])

      assert attr_of(html, "#code-slots", "aria-hidden") == "true"
      assert attr_of(html, "#code-slots", "phx-update") == "ignore"
    end

    test "the active slot uses the text-field ring: inset, full strength, never ring-ring/50" do
      classes = classes(render_otp([]), "[data-otp-slot]")

      assert "data-[active=true]:ring-[1.5px]" in classes
      assert "data-[active=true]:ring-inset" in classes
      assert "data-[active=true]:ring-ring" in classes
      assert "data-[active=true]:border-ring" in classes
      refute Enum.any?(classes, &String.contains?(&1, "ring-ring/"))
      refute Enum.any?(classes, &String.contains?(&1, "ring-[3px]"))
    end

    test "uses no physical direction utility, bare radius or palette colour" do
      classes = classes(render_otp([]), "[data-otp-slot]")

      refute Enum.any?(
               classes,
               &String.match?(
                 &1,
                 ~r/^(ml|mr|pl|pr|left|right)-|^(border|rounded)-[lr]\b|^text-(left|right)$/
               )
             )

      refute "rounded" in classes
    end

    test "a server value is drawn in the slots, a short one leaves the rest empty" do
      html = render_otp(value: "123")
      chars = for slot <- slots(html), do: slot |> LazyHTML.text() |> String.trim()

      assert chars == ["1", "2", "3", "", "", ""]
    end

    test "a value longer than the length is cut" do
      assert attr_of(render_otp(value: "1234567890"), "input", "value") == "123456"
    end

    test "length sets the number of slots and maxlength" do
      html = render_otp(length: 4)

      assert length(slots(html)) == 4
      assert attr_of(html, "input", "maxlength") == "4"
    end

    test "each slot has a fake caret that is hidden until the slot is active and empty" do
      html = render_otp([])

      assert "hidden" in classes(html, "[data-otp-caret]")
      assert "group-data-[caret=true]/slot:flex" in classes(html, "[data-otp-caret]")
      assert "bg-foreground" in classes(html, "[data-otp-caret] div")
      assert attr_of(html, "[data-otp-slot]", "data-caret") == "false"
    end
  end

  describe "groups" do
    test "groups of 3 and 3 draw one separator between them" do
      html = render_otp(groups: [3, 3])
      doc = LazyHTML.from_fragment(html)

      assert length(Enum.to_list(LazyHTML.query(doc, "[data-slot=input-otp-group]"))) == 2
      assert length(Enum.to_list(LazyHTML.query(doc, "[role=separator]"))) == 1
      assert length(slots(html)) == 6
      assert attr_of(html, "[role=separator]", "data-slot") == "input-otp-separator"
    end

    test "the separator is the Lucide minus, hidden from assistive technology" do
      html = render_otp(groups: [2, 2, 2])

      assert length(
               Enum.to_list(LazyHTML.query(LazyHTML.from_fragment(html), "[role=separator]"))
             ) == 2

      assert attr_of(html, "[role=separator] svg", "aria-hidden") == "true"
      assert html =~ ~s(d="M5 12h14")
    end

    test "no groups is one group and no separator" do
      html = render_otp([])

      assert attr_of(html, "[role=separator]", "data-slot") == nil

      assert length(
               Enum.to_list(
                 LazyHTML.query(LazyHTML.from_fragment(html), "[data-slot=input-otp-group]")
               )
             ) == 1
    end

    test "groups that do not add up to the length raise" do
      assert_raise ArgumentError, ~r/groups.*add up to `length` \(6\)/s, fn ->
        render_otp(groups: [3, 2])
      end
    end

    test "slot indexes run on across groups" do
      html = render_otp(groups: [2, 4])

      indexes =
        for slot <- slots(html), do: slot |> LazyHTML.attribute("data-otp-slot") |> List.first()

      assert indexes == ~w(0 1 2 3 4 5)
    end
  end

  describe "the hook" do
    test "is colocated: the root names it with a dot, never a global name" do
      html = render_otp([])

      assert attr_of(html, "#code-root", "phx-hook") =~ ~r/\.InputOtp$/
      refute attr_of(html, "#code-root", "phx-hook") =~ "Hooks."
    end

    test "the server's value is on the root as data-moja-value" do
      assert attr_of(render_otp(value: "42"), "#code-root", "data-moja-value") == "42"
      assert attr_of(render_otp([]), "#code-root", "data-moja-value") == ""
    end

    test "on_complete is a push to the event, with the target when given" do
      html = render_otp(on_complete: "verify")
      assert attr_of(html, "#code-root", "data-on-complete") =~ ~s("verify")

      html = render_otp(on_complete: "verify", target: "#panel")
      assert attr_of(html, "#code-root", "data-on-complete") =~ "#panel"
    end

    test "on_complete takes a %JS{} as it is" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <InputOtp.input_otp
          id="code"
          on_complete={Phoenix.LiveView.JS.push("done", value: %{from: "otp"})}
        />
        """)

      assert attr_of(html, "#code-root", "data-on-complete") =~ "done"
      assert attr_of(html, "#code-root", "data-on-complete") =~ "otp"
    end

    test "on_complete of another type raises" do
      assert_raise ArgumentError, ~r/on_complete as an event name or a %JS\{\}/, fn ->
        render_otp(on_complete: 3)
      end
    end

    test "there is no on_complete data when none is given" do
      assert attr_of(render_otp([]), "#code-root", "data-on-complete") == nil
    end
  end

  describe "with a form field" do
    test "id, name and value come from the field" do
      assigns = %{form: user_form(%{"code" => "123456"})}

      html =
        rendered_to_string(~H"""
        <InputOtp.input_otp id="user_code" field={@form[:code]} />
        """)

      assert attr_of(html, "input", "name") == "user[code]"
      assert attr_of(html, "input", "value") == "123456"
      assert attr_of(html, "input", "aria-invalid") == nil
      assert attr_of(html, "#user_code-root", "data-invalid") == nil
    end

    test "a used field with an error is aria-invalid and the slots turn destructive" do
      assigns = %{form: user_form(%{"code" => "12"}, code: {"is too short", []})}

      html =
        rendered_to_string(~H"""
        <InputOtp.input_otp id="user_code" field={@form[:code]} />
        """)

      assert attr_of(html, "input", "aria-invalid") == "true"
      assert attr_of(html, "#user_code-root", "data-invalid") == "true"

      assert "group-data-[invalid=true]/otp:border-destructive" in classes(
               html,
               "[data-otp-slot]"
             )
    end

    test "an unused field with an error shows no error" do
      assigns = %{form: user_form(%{}, code: {"can't be blank", []})}

      html =
        rendered_to_string(~H"""
        <InputOtp.input_otp id="user_code" field={@form[:code]} />
        """)

      assert attr_of(html, "input", "aria-invalid") == nil
    end

    test "inside a field, the label, the description and the error are wired to the input" do
      import MojaUI.Components.Field

      assigns = %{form: user_form(%{"code" => "12"}, code: {"can't be blank", []})}

      html =
        rendered_to_string(~H"""
        <.field :let={c} field={@form[:code]} label="Code" description="Sent by text">
          <InputOtp.input_otp {c} />
        </.field>
        """)

      assert attr_of(html, ~s(label[for="user_code"]), "for") == "user_code"
      assert attr_of(html, "input", "aria-describedby") == "user_code-description user_code-error"
      assert attr_of(html, "input", "aria-invalid") == "true"
    end
  end

  describe "the examples" do
    alias MojaUI.Examples.InputOtp.{Alphanumeric, Basic, Form, Separator, ServerValue}

    test "basic is English by default and Kiswahili on request" do
      with_locale("en", fn ->
        assert Basic.title() == "One-time code"
        html = render_component(Basic, id: "example")
        assert html =~ "Verification code"
        assert attr_of(html, ~s(label[for="example-code"]), "for") == "example-code"
        assert attr_of(html, "#example-code", "autocomplete") == "one-time-code"
      end)

      with_locale("sw", fn ->
        assert Basic.title() == "Msimbo wa mara moja"
        html = render_component(Basic, id: "example")
        assert html =~ "Msimbo wa uthibitisho"
        refute html =~ "Verification code"
      end)
    end

    test "separator is 3 and 3, alphanumeric is letters and digits" do
      html = with_locale("en", fn -> render_component(Separator, id: "example") end)

      assert length(
               Enum.to_list(LazyHTML.query(LazyHTML.from_fragment(html), "[role=separator]"))
             ) == 1

      html = with_locale("en", fn -> render_component(Alphanumeric, id: "example") end)
      assert attr_of(html, "#example-code", "inputmode") == "text"
    end

    test "form names its error through aria-describedby once the input has been used" do
      html = with_locale("en", fn -> render_component(Form, id: "example") end)

      assert attr_of(html, "#verify_code", "aria-describedby") == "verify_code-description"
      assert attr_of(html, "#verify_code", "name") == "verify[code]"
      assert html =~ "We sent it to your phone."
      refute html =~ "role=\"alert\""
    end

    test "the server example shows the server's value in the slots" do
      html = with_locale("sw", fn -> render_component(ServerValue, id: "example") end)

      assert html =~ "Jaza 123456"
      assert html =~ "Futa"
      assert attr_of(html, "#example-code-root", "data-moja-value") == ""
    end
  end

  describe "looks and answers" do
    test "separate gives each slot its own box, and sizes change it" do
      html = render_otp(variant: "separate", size: "lg")
      slot = classes(html, "[data-otp-slot]")

      assert "rounded-md" in slot
      assert "border-s" in slot
      assert "h-10" in slot
      refute "h-9" in slot
      assert "gap-2" in classes(html, "[data-slot=input-otp-group]")
    end

    test "mask draws dots, and the input keeps the code" do
      html = render_otp(value: "12", mask: true)
      chars = for slot <- slots(html), do: slot |> LazyHTML.text() |> String.trim()

      assert chars == ["•", "•", "", "", "", ""]
      assert attr_of(html, "input", "value") == "12"
    end

    test "success: nothing by default, an empty message place, then the tick and the words" do
      refute render_otp([]) =~ "role=\"status\""

      waiting = render_otp(success: false)
      assert waiting =~ "role=\"status\""
      refute waiting =~ "input-otp-success"

      html = with_locale("en", fn -> render_otp(success: true) end)
      assert attr_of(html, "#code-root", "data-success") == "true"
      assert html =~ "input-otp-success"
      assert html =~ "Code accepted"

      assert with_locale("sw", fn -> render_otp(success: true) end) =~ "Msimbo umekubaliwa"
    end

    test "a refused code is never shown as accepted" do
      html = render_otp(success: true, invalid: true)
      assert attr_of(html, "#code-root", "data-success") == nil
      refute html =~ "input-otp-success"
    end

    test "movement only when asked" do
      assert attr_of(render_otp([]), "#code-root", "data-animate") == nil
      assert "duration-(--motion-slow)" in classes(render_otp(animate: true), "#code-slots")
    end
  end
end
