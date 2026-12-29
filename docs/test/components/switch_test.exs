defmodule MojaUIDocs.Components.SwitchTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.{Field, Switch}

  defp render_switch(extra) do
    assigns = %{extra: extra}

    rendered_to_string(~H"""
    <Switch.switch {@extra} />
    """)
  end

  defp user_form(params, errors \\ []), do: to_form(params, as: "user", errors: errors)

  defp render_field_form(form, extra \\ []) do
    assigns = %{form: form, extra: extra}

    rendered_to_string(~H"""
    <Field.field :let={c} field={@form[:alerts]} label="Alerts" orientation="horizontal" {@extra}>
      <Switch.switch {c} />
    </Field.field>
    """)
  end

  describe "the box" do
    test "is shadcn's switch: a native checkbox with role switch, h-[1.15rem] w-8, rounded-full" do
      html = render_switch(id: "alerts", name: "alerts")
      classes = classes(html, "input[type=checkbox]")

      for class <- ~w(peer inline-flex shrink-0 appearance-none items-center rounded-full border
                      border-transparent bg-muted-foreground/80 shadow-xs h-[1.15rem] w-8 checked:bg-primary
                      dark:bg-muted-foreground/65 dark:checked:bg-primary) do
        assert class in classes, "missing #{class}"
      end

      assert attr_of(html, "input[type=checkbox]", "role") == "switch"
      assert attr_of(html, "input[type=checkbox]", "data-slot") == "switch"
      assert attr_of(html, "input[type=checkbox]", "data-size") == "default"
      refute "rounded-md" in classes
    end

    test "size sm is h-3.5 w-6 with a size-3 thumb" do
      html = render_switch(id: "alerts", size: "sm")
      classes = classes(html, "input[type=checkbox]")

      assert "h-3.5" in classes
      assert "w-6" in classes
      refute "w-8" in classes
      assert "size-3" in classes(html, "[data-slot=switch-thumb]")
      assert attr_of(html, "input[type=checkbox]", "data-size") == "sm"
    end

    test "an unknown size raises with the allowed values" do
      assert_raise ArgumentError,
                   ~r/invalid value "huge" for attribute size.*"default", "lg", "sm"/,
                   fn ->
                     render_switch(id: "x", size: "huge")
                   end
    end

    test "the thumb moves with the input's checked state, and the other way in rtl" do
      thumb = classes(render_switch(id: "x"), "[data-slot=switch-thumb]")

      for class <- [
            "pointer-events-none",
            "absolute",
            "flex",
            "rounded-full",
            "bg-background",
            "size-4",
            "peer-checked:translate-x-[calc(100%-2px)]",
            "rtl:peer-checked:-translate-x-[calc(100%-2px)]",
            "dark:bg-foreground",
            "dark:peer-checked:bg-primary-foreground"
          ] do
        assert class in thumb, "missing #{class}"
      end

      assert "start-px" in thumb
    end

    test "draws no focus ring of its own: the global outline does it" do
      classes = classes(render_switch(id: "x"), "input[type=checkbox]")

      refute "outline-none" in classes
      refute Enum.any?(classes, &String.contains?(&1, "ring-ring"))
      refute "focus-visible:ring-[3px]" in classes
    end

    test "keeps shadcn's aria-invalid and disabled classes" do
      classes = classes(render_switch(id: "x"), "input[type=checkbox]")

      assert "aria-invalid:border-destructive" in classes
      assert "disabled:opacity-50" in classes
      assert "disabled:cursor-not-allowed" in classes
    end

    test "sits first in a horizontal field" do
      html = render_switch(id: "x")
      assert "group-data-[orientation=horizontal]/field:order-first" in classes(html, "span")
    end

    test "the caller's class wins" do
      classes = classes(render_switch(id: "x", class: "w-10"), "input[type=checkbox]")

      assert "w-10" in classes
      refute "w-8" in classes
    end
  end

  describe "state and form values" do
    test "sends false first, then true when on" do
      html = render_switch(id: "x", name: "alerts")

      assert attr_of(html, "input[type=hidden]", "value") == "false"
      assert attr_of(html, "input[type=checkbox]", "value") == "true"
      assert attr_of(html, "input[type=checkbox]", "checked") == nil
    end

    test "checked, or a form value of true or \"true\", turns it on" do
      assert attr_of(render_switch(name: "a", checked: true), "input[type=checkbox]", "checked") ==
               ""

      assert attr_of(render_switch(name: "a", value: true), "input[type=checkbox]", "checked") ==
               ""

      assert attr_of(render_switch(name: "a", value: "true"), "input[type=checkbox]", "checked") ==
               ""

      assert attr_of(render_switch(name: "a", value: "false"), "input[type=checkbox]", "checked") ==
               nil
    end

    test "hidden_input false drops the hidden field, and no name drops it too" do
      assert attr_of(render_switch(name: "a", hidden_input: false), "input[type=hidden]", "name") ==
               nil

      assert attr_of(render_switch(id: "x"), "input[type=hidden]", "name") == nil
    end

    test "disabled disables the switch and its hidden input" do
      html = render_switch(name: "a", disabled: true)

      assert attr_of(html, "input[type=checkbox]", "disabled") == ""
      assert attr_of(html, "input[type=hidden]", "disabled") == ""
    end

    test "aria-label and phx-* are spread on the input" do
      html = render_switch(id: "x", "aria-label": "Wi-Fi", "phx-click": "go")

      assert attr_of(html, "input[type=checkbox]", "aria-label") == "Wi-Fi"
      assert attr_of(html, "input[type=checkbox]", "phx-click") == "go"
    end
  end

  describe "with a form field" do
    test "id, name and state come from the field" do
      assigns = %{form: user_form(%{"alerts" => "true"})}

      html =
        rendered_to_string(~H"""
        <Switch.switch field={@form[:alerts]} />
        """)

      assert attr_of(html, "input[type=checkbox]", "id") == "user_alerts"
      assert attr_of(html, "input[type=checkbox]", "name") == "user[alerts]"
      assert attr_of(html, "input[type=checkbox]", "checked") == ""
      assert attr_of(html, "input[type=checkbox]", "aria-invalid") == nil
    end

    test "a used field with an error is aria-invalid" do
      assigns = %{form: user_form(%{"alerts" => "false"}, alerts: {"must be on", []})}

      html =
        rendered_to_string(~H"""
        <Switch.switch field={@form[:alerts]} />
        """)

      assert attr_of(html, "input[type=checkbox]", "aria-invalid") == "true"
    end

    test "an unused field with an error is not aria-invalid" do
      untouched = user_form(%{"_unused_alerts" => ""}, alerts: {"must be on", []})
      no_params = user_form(%{}, alerts: {"must be on", []})

      for {name, form} <- [untouched: untouched, no_params: no_params] do
        assigns = %{form: form}

        html =
          rendered_to_string(~H"""
          <Switch.switch field={@form[:alerts]} />
          """)

        assert attr_of(html, "input[type=checkbox]", "aria-invalid") == nil,
               "#{name} showed an error"
      end
    end

    test "a used field with no errors is not aria-invalid" do
      assigns = %{form: user_form(%{"alerts" => "true"})}

      html =
        rendered_to_string(~H"""
        <Switch.switch field={@form[:alerts]} />
        """)

      assert attr_of(html, "input[type=checkbox]", "aria-invalid") == nil
    end
  end

  describe "inside <.field>" do
    test "the label is for the switch, and an error is announced through aria-describedby" do
      html = render_field_form(user_form(%{"alerts" => "false"}, alerts: {"must be on", []}))

      assert attr_of(html, "label", "for") == "user_alerts"
      assert attr_of(html, "input[type=checkbox]", "id") == "user_alerts"
      assert attr_of(html, "input[type=checkbox]", "aria-invalid") == "true"
      assert attr_of(html, "input[type=checkbox]", "aria-describedby") == "user_alerts-error"
      assert attr_of(html, "[role=alert]", "id") == "user_alerts-error"
    end

    test "no error before the field is used" do
      html = render_field_form(user_form(%{"_unused_alerts" => ""}, alerts: {"must be on", []}))

      assert attr_of(html, "input[type=checkbox]", "aria-invalid") == nil
      assert attr_of(html, "[role=alert]", "id") == nil
    end

    test "a description is named by aria-describedby, and a disabled field disables the switch" do
      html =
        render_field_form(user_form(%{"alerts" => "true"}),
          description: "Sent by email.",
          disabled: true
        )

      assert attr_of(html, "input[type=checkbox]", "aria-describedby") ==
               "user_alerts-description"

      assert attr_of(html, "input[type=checkbox]", "disabled") == ""
    end
  end

  describe "the examples" do
    alias MojaUI.Examples.Switch.{Basic, Disabled, WithField, WithLabel}

    test "basic names each switch with aria-label, in English and in Kiswahili" do
      en = with_locale("en", fn -> render_component(Basic, id: "example") end)
      sw = with_locale("sw", fn -> render_component(Basic, id: "example") end)

      assert attr_of(en, "#example-off", "aria-label") == "Airplane mode"
      assert attr_of(sw, "#example-off", "aria-label") == "Hali ya ndege"
      assert attr_of(en, "#example-on", "checked") == ""
      assert attr_of(en, "#example-small", "data-size") == "sm"
    end

    test "with_label ties each label to its switch" do
      html = with_locale("en", fn -> render_component(WithLabel, id: "example") end)

      assert attr_of(html, ~s(label[for="example-airplane"]), "for") == "example-airplane"
      assert attr_of(html, "#example-emails", "aria-describedby") == "example-emails-description"
      assert html =~ "Marketing emails"
    end

    test "with_field shows a description and an error, in both languages" do
      en = with_locale("en", fn -> render_component(WithField, id: "example") end)
      sw = with_locale("sw", fn -> render_component(WithField, id: "example") end)

      assert attr_of(en, "#example-consent", "aria-invalid") == "true"
      assert attr_of(en, "#example-alerts", "aria-invalid") == nil
      assert en =~ "Turn this on to continue."
      assert sw =~ "Washa hii ili kuendelea."
    end

    test "every example is Kiswahili on request" do
      for module <- [Basic, Disabled, WithField, WithLabel] do
        en = with_locale("en", fn -> render_component(module, id: "example") end)
        sw = with_locale("sw", fn -> render_component(module, id: "example") end)
        assert en != sw, "#{inspect(module)} did not change with the locale"
      end
    end
  end
end
