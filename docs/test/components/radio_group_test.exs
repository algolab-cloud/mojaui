defmodule MojaUIDocs.Components.RadioGroupTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.{Field, RadioGroup}

  defp render_group(extra, items \\ default_items()) do
    assigns = %{extra: extra, items: items}

    rendered_to_string(~H"""
    <RadioGroup.radio_group {@extra}>
      <:item :for={item <- @items} {item} />
    </RadioGroup.radio_group>
    """)
  end

  defp default_items do
    [
      %{value: "free", label: "Free"},
      %{value: "pro", label: "Pro", description: "Billed monthly."},
      %{value: "team", label: "Team", disabled: true}
    ]
  end

  defp user_form(params, errors \\ []), do: to_form(params, as: "user", errors: errors)

  defp render_field_form(form, extra \\ []) do
    assigns = %{form: form, extra: extra}

    rendered_to_string(~H"""
    <Field.field :let={c} field={@form[:plan]} label="Plan" {@extra}>
      <RadioGroup.radio_group {c} aria-labelledby="user_plan-label">
        <:item value="free" label="Free" />
        <:item value="pro" label="Pro" />
      </RadioGroup.radio_group>
    </Field.field>
    """)
  end

  defp radios(html),
    do: html |> LazyHTML.from_fragment() |> LazyHTML.query("input[type=radio]") |> Enum.to_list()

  defp node_attr(node, name), do: node |> LazyHTML.attribute(name) |> List.first()

  describe "the group" do
    test "is a radiogroup that grids its items with gap-3, and carries its name through" do
      html = render_group(id: "plan", name: "plan", "aria-label": "Plan")

      assert attr_of(html, "[role=radiogroup]", "id") == "plan"
      assert attr_of(html, "[role=radiogroup]", "aria-label") == "Plan"
      assert attr_of(html, "[role=radiogroup]", "data-slot") == "radio-group"
      assert attr_of(html, "[role=radiogroup]", "data-orientation") == "vertical"

      for class <- ~w(grid gap-3) do
        assert class in classes(html, "[role=radiogroup]")
      end
    end

    test "horizontal wraps in a row" do
      html = render_group(id: "plan", orientation: "horizontal")
      classes = classes(html, "[role=radiogroup]")

      assert "flex" in classes
      assert "flex-wrap" in classes
      refute "grid" in classes
      assert attr_of(html, "[role=radiogroup]", "data-orientation") == "horizontal"
    end

    test "an unknown orientation raises" do
      assert_raise ArgumentError, ~r/invalid value "diagonal" for attribute orientation/, fn ->
        render_group(id: "plan", orientation: "diagonal")
      end
    end

    test "no id and no field raises, naming both" do
      assert_raise ArgumentError, ~r/`field` or `id`/, fn -> render_group(name: "plan") end
    end

    test "the caller's class is merged on the group" do
      html = render_group(id: "plan", class: "gap-6")
      assert "gap-6" in classes(html, "[role=radiogroup]")
      refute "gap-3" in classes(html, "[role=radiogroup]")
    end
  end

  describe "the radios" do
    test "are shadcn's: size-4, rounded-full, bordered, with a shadow and a dot" do
      html = render_group(id: "plan", name: "plan")
      [free | _] = radios(html)
      classes = free |> node_attr("class") |> String.split()

      for class <- ~w(peer aspect-square size-4 shrink-0 appearance-none rounded-full border
                      border-muted-foreground text-primary shadow-xs dark:bg-input/30) do
        assert class in classes, "missing #{class}"
      end

      refute "outline-none" in classes
      refute Enum.any?(classes, &String.contains?(&1, "ring-ring"))
      assert node_attr(free, "data-slot") == "radio-group-item"

      assert "peer-checked:scale-100" in classes(html, "svg")
      assert "fill-primary" in classes(html, "svg")
      assert "size-2" in classes(html, "svg")
    end

    test "share one name, take ids from the group and carry their values" do
      html = render_group(id: "plan", name: "plan[tier]")
      radios = radios(html)

      assert Enum.map(radios, &node_attr(&1, "name")) == [
               "plan[tier]",
               "plan[tier]",
               "plan[tier]"
             ]

      assert Enum.map(radios, &node_attr(&1, "id")) == ["plan-free", "plan-pro", "plan-team"]
      assert Enum.map(radios, &node_attr(&1, "value")) == ["free", "pro", "team"]
    end

    test "without a name they share the group's id, so the arrow keys still move" do
      html = render_group(id: "plan")
      assert radios(html) |> Enum.map(&node_attr(&1, "name")) |> Enum.uniq() == ["plan"]
    end

    test "the value checks one radio, compared as a string" do
      assert checked(render_group(id: "p", value: "pro")) == ["pro"]
      assert checked(render_group(id: "p", value: :pro)) == ["pro"]
      assert checked(render_group(id: "p")) == []
      assert checked(render_group(id: "p", value: "nope")) == []
    end

    defp checked(html) do
      for radio <- radios(html),
          LazyHTML.attribute(radio, "checked") != [],
          do: node_attr(radio, "value")
    end

    test "each label is for its radio, and a description is named by aria-describedby" do
      html = render_group(id: "plan")

      assert attr_of(html, ~s(label[for="plan-pro"]), "for") == "plan-pro"
      assert attr_of(html, "#plan-pro", "aria-describedby") == "plan-pro-description"
      assert attr_of(html, "#plan-pro-description", "id") == "plan-pro-description"
      assert attr_of(html, "#plan-free", "aria-describedby") == nil
    end

    test "an item can set its own id" do
      html = render_group([id: "plan"], [%{value: "free", label: "Free", id: "the-free-one"}])
      assert attr_of(html, "input[type=radio]", "id") == "the-free-one"
      assert attr_of(html, "label", "for") == "the-free-one"
    end

    test "a disabled item, and a disabled group" do
      html = render_group(id: "plan")

      assert radios(html) |> Enum.map(&(LazyHTML.attribute(&1, "disabled") != [])) == [
               false,
               false,
               true
             ]

      html = render_group(id: "plan", disabled: true)
      assert radios(html) |> Enum.all?(&(LazyHTML.attribute(&1, "disabled") != []))
      assert attr_of(html, "[role=radiogroup]", "aria-disabled") == "true"
    end

    test "the inner block receives what a hand-written item needs" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <RadioGroup.radio_group :let={g} id="plan" name="plan" value="b" aria-label="Plan" disabled>
          <RadioGroup.radio_group_item {g} value="a" id="plan-a" />
          <RadioGroup.radio_group_item {g} value="b" id="plan-b" />
        </RadioGroup.radio_group>
        """)

      assert checked(html) == ["b"]
      assert attr_of(html, "#plan-a", "name") == "plan"
      assert attr_of(html, "#plan-a", "disabled") == ""
    end
  end

  describe "with a form field" do
    test "id, name and the chosen value come from the field" do
      assigns = %{form: user_form(%{"plan" => "pro"})}

      html =
        rendered_to_string(~H"""
        <RadioGroup.radio_group field={@form[:plan]} aria-label="Plan">
          <:item value="free" label="Free" />
          <:item value="pro" label="Pro" />
        </RadioGroup.radio_group>
        """)

      assert attr_of(html, "[role=radiogroup]", "id") == "user_plan"
      assert attr_of(html, "input[type=radio]", "name") == "user[plan]"
      assert attr_of(html, "input[type=radio]", "id") == "user_plan-free"
      assert checked(html) == ["pro"]
      assert attr_of(html, "[role=radiogroup]", "aria-invalid") == nil
    end

    test "a used field with an error makes the group and every radio aria-invalid" do
      assigns = %{form: user_form(%{"plan" => ""}, plan: {"can't be blank", []})}

      html =
        rendered_to_string(~H"""
        <RadioGroup.radio_group field={@form[:plan]} aria-label="Plan">
          <:item value="free" label="Free" />
          <:item value="pro" label="Pro" />
        </RadioGroup.radio_group>
        """)

      assert attr_of(html, "[role=radiogroup]", "aria-invalid") == "true"
      assert radios(html) |> Enum.map(&node_attr(&1, "aria-invalid")) == ["true", "true"]
    end

    test "an unused field with an error is not aria-invalid" do
      untouched = user_form(%{"_unused_plan" => ""}, plan: {"can't be blank", []})
      no_params = user_form(%{}, plan: {"can't be blank", []})

      for {name, form} <- [untouched: untouched, no_params: no_params] do
        assigns = %{form: form}

        html =
          rendered_to_string(~H"""
          <RadioGroup.radio_group field={@form[:plan]} aria-label="Plan">
            <:item value="free" label="Free" />
          </RadioGroup.radio_group>
          """)

        assert attr_of(html, "[role=radiogroup]", "aria-invalid") == nil,
               "#{name} showed an error"

        assert attr_of(html, "input[type=radio]", "aria-invalid") == nil
      end
    end

    test "a used field with no errors is not aria-invalid" do
      assigns = %{form: user_form(%{"plan" => "pro"})}

      html =
        rendered_to_string(~H"""
        <RadioGroup.radio_group field={@form[:plan]} aria-label="Plan">
          <:item value="pro" label="Pro" />
        </RadioGroup.radio_group>
        """)

      assert attr_of(html, "input[type=radio]", "aria-invalid") == nil
    end
  end

  describe "inside <.field>" do
    test "an error is announced through the group's aria-describedby, and the radios are invalid" do
      html = render_field_form(user_form(%{"plan" => ""}, plan: {"can't be blank", []}))

      assert attr_of(html, "[role=radiogroup]", "aria-describedby") == "user_plan-error"
      assert attr_of(html, "[role=radiogroup]", "aria-invalid") == "true"
      assert attr_of(html, "[role=radiogroup]", "aria-labelledby") == "user_plan-label"
      assert attr_of(html, "label[for=user_plan]", "id") == "user_plan-label"
      assert attr_of(html, "input[type=radio]", "aria-invalid") == "true"
      assert attr_of(html, "[role=alert]", "id") == "user_plan-error"
    end

    test "no error before the field is used" do
      html = render_field_form(user_form(%{"_unused_plan" => ""}, plan: {"can't be blank", []}))

      assert attr_of(html, "[role=radiogroup]", "aria-invalid") == nil
      assert attr_of(html, "[role=radiogroup]", "aria-describedby") == nil
      assert attr_of(html, "[role=alert]", "id") == nil
    end

    test "a description is named by aria-describedby, and a disabled field disables the radios" do
      html =
        render_field_form(user_form(%{"plan" => "pro"}), description: "Pick one.", disabled: true)

      assert attr_of(html, "[role=radiogroup]", "aria-describedby") == "user_plan-description"
      assert radios(html) |> Enum.all?(&(LazyHTML.attribute(&1, "disabled") != []))
    end
  end

  describe "the examples" do
    alias MojaUI.Examples.RadioGroup.{Basic, Disabled, Horizontal, WithField}

    test "basic is English by default and Kiswahili on request" do
      en = with_locale("en", fn -> render_component(Basic, id: "example") end)
      sw = with_locale("sw", fn -> render_component(Basic, id: "example") end)

      assert en =~ "Comfortable"
      assert sw =~ "Wa kustarehesha"
      assert attr_of(en, "[role=radiogroup]", "aria-label") == "Density"
      assert attr_of(sw, "[role=radiogroup]", "aria-label") == "Msongamano"
      assert checked(en) == ["comfortable"]
    end

    test "with_field shows a description and an error, in both languages" do
      en = with_locale("en", fn -> render_component(WithField, id: "example") end)
      sw = with_locale("sw", fn -> render_component(WithField, id: "example") end)

      assert attr_of(en, "#example-plan", "aria-invalid") == "true"
      assert attr_of(en, "#example-size", "aria-invalid") == nil
      assert attr_of(en, "#example-size", "aria-describedby") == "example-size-description"
      assert en =~ "Choose a plan to continue."
      assert sw =~ "Chagua mpango ili kuendelea."
    end

    test "horizontal and disabled render in both languages" do
      for module <- [Basic, Disabled, Horizontal, WithField] do
        en = with_locale("en", fn -> render_component(module, id: "example") end)
        sw = with_locale("sw", fn -> render_component(module, id: "example") end)
        assert en != sw, "#{inspect(module)} did not change with the locale"
      end

      html = with_locale("en", fn -> render_component(Horizontal, id: "example") end)
      assert attr_of(html, "[role=radiogroup]", "data-orientation") == "horizontal"
    end

    test "disabled has a disabled item and a disabled group" do
      html = with_locale("en", fn -> render_component(Disabled, id: "example") end)

      assert attr_of(html, "#example-one-team", "disabled") == ""
      assert attr_of(html, "#example-one-free", "disabled") == nil
      assert attr_of(html, "#example-all-free", "disabled") == ""
    end
  end

  describe "cards and sizes" do
    defp render_cards(extra) do
      assigns = %{extra: Map.new(extra)}

      rendered_to_string(~H"""
      <RadioGroup.radio_group id="send" value="sms" aria-label="Send" {@extra}>
        <:item value="sms" icon="phone" label="SMS" description="At once" />
        <:item value="mail" label="Mail" disabled />
      </RadioGroup.radio_group>
      """)
    end

    test "a card is the label of its radio, named by the label and described by the help" do
      html = render_cards(variant: "card")

      assert attr_of(html, "[data-slot=radio-group-card]", "for") == "send-sms"
      assert "has-[:checked]:border-primary" in classes(html, "[data-slot=radio-group-card]")
      assert attr_of(html, "#send-sms", "aria-labelledby") == "send-sms-label"
      assert attr_of(html, "#send-sms", "aria-describedby") == "send-sms-description"
      assert attr_of(html, "#send-sms", "checked") == ""
      assert attr_of(html, "#send-mail", "disabled") == ""
      refute html =~ "radio-group-row"
    end

    test "flat cards share the width" do
      group = classes(render_cards(variant: "card", orientation: "horizontal"), "#send")
      assert "grid" in group
      refute "flex" in group
      assert "items-stretch" in group
      refute "items-center" in group
    end

    test "the default draws rows, as before" do
      html = render_cards([])
      assert html =~ "radio-group-row"
      refute html =~ "radio-group-card"
    end

    test "size changes the radio and its dot" do
      html = render_cards(size: "lg")
      assert "size-5" in classes(html, "#send-sms")
      assert "size-2.5" in classes(html, "[data-slot=radio-group-item-wrapper] svg")
    end
  end
end
