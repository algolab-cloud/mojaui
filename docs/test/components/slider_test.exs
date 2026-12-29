defmodule MojaUIDocs.Components.SliderTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.{Field, Slider}

  defp render_slider(extra) do
    assigns = %{extra: extra}

    rendered_to_string(~H"""
    <Slider.slider {@extra} />
    """)
  end

  defp user_form(params, errors \\ []), do: to_form(params, as: "user", errors: errors)

  defp render_field_form(form, extra \\ []) do
    assigns = %{form: form, extra: extra}

    rendered_to_string(~H"""
    <Field.field :let={c} field={@form[:volume]} label="Volume" {@extra}>
      <Slider.slider {c} />
    </Field.field>
    """)
  end

  describe "the control" do
    test "is a native range input" do
      html = render_slider(id: "volume", name: "volume", value: 40, min: 0, max: 100, step: 5)

      assert attr_of(html, "input", "type") == "range"
      assert attr_of(html, "input", "name") == "volume"
      assert attr_of(html, "input", "value") == "40"
      assert attr_of(html, "input", "min") == "0"
      assert attr_of(html, "input", "max") == "100"
      assert attr_of(html, "input", "step") == "5"
      assert attr_of(html, "input", "data-slot") == "slider"
    end

    test "defaults to a 0 to 100 range in steps of 1" do
      html = render_slider(id: "volume")

      assert attr_of(html, "input", "min") == "0"
      assert attr_of(html, "input", "max") == "100"
      assert attr_of(html, "input", "step") == "1"
      assert attr_of(html, "input", "value") == nil
    end

    test "is shadcn's slider: a h-1.5 muted track, a primary range and a size-4 thumb" do
      classes = classes(render_slider(id: "volume"), "input")

      for class <- ~w(relative block h-4 w-full appearance-none bg-transparent
                      [&::-webkit-slider-runnable-track]:h-1.5
                      [&::-webkit-slider-runnable-track]:rounded-full
                      [&::-webkit-slider-thumb]:size-4 [&::-webkit-slider-thumb]:rounded-full
                      [&::-webkit-slider-thumb]:border-primary
                      [&::-webkit-slider-thumb]:bg-white [&::-webkit-slider-thumb]:shadow-sm
                      [&::-moz-range-track]:h-1.5 [&::-moz-range-track]:bg-muted
                      [&::-moz-range-progress]:bg-primary [&::-moz-range-thumb]:size-4
                      [&::-moz-range-thumb]:rounded-full [&::-moz-range-thumb]:border-primary
                      [&::-moz-range-thumb]:bg-white disabled:opacity-50) do
        assert class in classes, "missing #{class}"
      end
    end

    test "draws no focus ring of its own: the global outline does it" do
      classes = classes(render_slider(id: "volume"), "input")

      refute "outline-none" in classes
      refute Enum.any?(classes, &String.contains?(&1, "ring-ring"))
    end

    test "the track's fill follows the value: a fraction of the range, as a custom property" do
      assert attr_of(render_slider(id: "v", value: 0), "input", "style") ==
               "--moja-slider-fraction: 0.0"

      assert attr_of(render_slider(id: "v", value: 50), "input", "style") ==
               "--moja-slider-fraction: 0.5"

      assert attr_of(render_slider(id: "v", value: 100), "input", "style") ==
               "--moja-slider-fraction: 1.0"

      assert attr_of(render_slider(id: "v", value: "250", min: 0, max: 500), "input", "style") ==
               "--moja-slider-fraction: 0.5"

      assert attr_of(render_slider(id: "v", value: 15, min: 10, max: 20), "input", "style") ==
               "--moja-slider-fraction: 0.5"
    end

    test "a value outside the range, or none at all, stays inside 0 to 1" do
      assert attr_of(render_slider(id: "v", value: 500), "input", "style") ==
               "--moja-slider-fraction: 1.0"

      assert attr_of(render_slider(id: "v", value: -5), "input", "style") ==
               "--moja-slider-fraction: 0.0"

      # The browser starts a range input in the middle.
      assert attr_of(render_slider(id: "v"), "input", "style") == "--moja-slider-fraction: 0.5"
    end

    test "the track's gradient ends at the thumb's centre, and flips in rtl" do
      classes = classes(render_slider(id: "v"), "input")

      assert Enum.any?(
               classes,
               &(&1 =~ "[&::-webkit-slider-runnable-track]:bg-[linear-gradient(to_right")
             )

      assert Enum.any?(
               classes,
               &(&1 =~ "rtl:[&::-webkit-slider-runnable-track]:bg-[linear-gradient(to_left")
             )

      assert Enum.any?(classes, &(&1 =~ "var(--moja-slider-fraction"))
    end

    test "the caller's class wins" do
      classes = classes(render_slider(id: "v", class: "h-6 w-48"), "input")

      assert "h-6" in classes
      refute "h-4" in classes
      assert "w-48" in classes
    end

    test "disabled, aria-label and phx-* are spread" do
      html = render_slider(id: "v", disabled: true, "aria-label": "Volume", "phx-debounce": "100")

      assert attr_of(html, "input", "disabled") == ""
      assert attr_of(html, "input", "aria-label") == "Volume"
      assert attr_of(html, "input", "phx-debounce") == "100"
    end
  end

  describe "with a form field" do
    test "id, name and value come from the field" do
      assigns = %{form: user_form(%{"volume" => "30"})}

      html =
        rendered_to_string(~H"""
        <Slider.slider field={@form[:volume]} />
        """)

      assert attr_of(html, "input", "id") == "user_volume"
      assert attr_of(html, "input", "name") == "user[volume]"
      assert attr_of(html, "input", "value") == "30"
      assert attr_of(html, "input", "style") == "--moja-slider-fraction: 0.3"
      assert attr_of(html, "input", "aria-invalid") == nil
    end

    test "a used field with an error is aria-invalid" do
      assigns = %{form: user_form(%{"volume" => "5"}, volume: {"is too low", []})}

      html =
        rendered_to_string(~H"""
        <Slider.slider field={@form[:volume]} />
        """)

      assert attr_of(html, "input", "aria-invalid") == "true"
    end

    test "an unused field with an error is not aria-invalid" do
      untouched = user_form(%{"_unused_volume" => ""}, volume: {"is too low", []})
      no_params = user_form(%{}, volume: {"is too low", []})

      for {name, form} <- [untouched: untouched, no_params: no_params] do
        assigns = %{form: form}

        html =
          rendered_to_string(~H"""
          <Slider.slider field={@form[:volume]} />
          """)

        assert attr_of(html, "input", "aria-invalid") == nil, "#{name} showed an error"
      end
    end

    test "a used field with no errors is not aria-invalid" do
      assigns = %{form: user_form(%{"volume" => "30"})}

      html =
        rendered_to_string(~H"""
        <Slider.slider field={@form[:volume]} />
        """)

      assert attr_of(html, "input", "aria-invalid") == nil
    end
  end

  describe "inside <.field>" do
    test "the label is for the slider, and an error is announced through aria-describedby" do
      html = render_field_form(user_form(%{"volume" => "5"}, volume: {"is too low", []}))

      assert attr_of(html, "label", "for") == "user_volume"
      assert attr_of(html, "input", "id") == "user_volume"
      assert attr_of(html, "input", "aria-invalid") == "true"
      assert attr_of(html, "input", "aria-describedby") == "user_volume-error"
      assert attr_of(html, "[role=alert]", "id") == "user_volume-error"
    end

    test "no error before the field is used" do
      html = render_field_form(user_form(%{"_unused_volume" => ""}, volume: {"is too low", []}))

      assert attr_of(html, "input", "aria-invalid") == nil
      assert attr_of(html, "input", "aria-describedby") == nil
      assert attr_of(html, "[role=alert]", "id") == nil
    end

    test "a description is named by aria-describedby, and a disabled field disables the slider" do
      html =
        render_field_form(user_form(%{"volume" => "20"}),
          description: "How loud.",
          disabled: true
        )

      assert attr_of(html, "input", "aria-describedby") == "user_volume-description"
      assert attr_of(html, "input", "disabled") == ""
    end
  end

  describe "several handles" do
    test "a list gives a native input for each number, sent as a list, lowest first" do
      html = render_slider(id: "price", name: "price", value: [80, 20], step: 5)

      assert attr_of(html, "#price-slider", "role") == "group"
      assert attr_of(html, "#price-slider", "style") == "--low: 0.2; --high: 0.8"
      assert attr_of(html, "#price", "value") == "20"
      assert attr_of(html, "#price-2", "value") == "80"

      for id <- ["#price", "#price-2"] do
        assert attr_of(html, id, "type") == "range"
        assert attr_of(html, id, "name") == "price[]"
        assert attr_of(html, id, "step") == "5"
      end

      # a name that already asks for a list stays as it is
      html = render_slider(id: "price", name: "price[]", value: [1, 2])
      assert attr_of(html, "#price", "name") == "price[]"
    end

    test "each handle has a name, in English and Kiswahili, or one of the caller's" do
      names = fn locale, extra ->
        html =
          with_locale(locale, fn -> render_slider([id: "v", value: [1, 2]] ++ extra) end)

        {attr_of(html, "#v", "aria-label"), attr_of(html, "#v-2", "aria-label")}
      end

      assert names.("en", []) == {"Lowest value", "Highest value"}
      assert names.("sw", []) == {"Thamani ndogo zaidi", "Thamani kubwa zaidi"}
      assert names.("en", labels: ["From", "To"]) == {"From", "To"}

      three = with_locale("en", fn -> render_slider(id: "v", value: [1, 2, 3]) end)
      assert attr_of(three, "#v-3", "aria-label") == "Value 3 of 3"
    end

    test "a form field with a list gives names and values; the field's label names the group" do
      html =
        render_field_form(user_form(%{"volume" => ["10", "60"]}, volume: {"is too low", []}))

      assert attr_of(html, "#user_volume", "name") == "user[volume][]"
      assert attr_of(html, "#user_volume", "value") == "10"
      assert attr_of(html, "#user_volume-2", "value") == "60"
      assert attr_of(html, "#user_volume-slider", "aria-labelledby") == "user_volume-label"
      assert attr_of(html, "#user_volume-slider", "aria-describedby") == "user_volume-error"
      assert attr_of(html, "#user_volume-slider", "aria-invalid") == nil
      assert attr_of(html, "#user_volume-2", "aria-invalid") == "true"
    end

    test "a name goes to the group, phx-* and form to every input" do
      html =
        render_slider(
          id: "v",
          value: [1, 2],
          form: "f",
          "aria-label": "Price",
          "phx-debounce": "300"
        )

      assert attr_of(html, "#v-slider", "aria-label") == "Price"
      assert attr_of(html, "#v-slider", "phx-debounce") == nil
      assert attr_of(html, "#v", "phx-debounce") == "300"
      assert attr_of(html, "#v-2", "phx-debounce") == "300"
      assert attr_of(html, "#v-2", "form") == "f"
    end

    test "disabled turns every handle off" do
      html = render_slider(id: "v", value: [1, 2], disabled: true)
      assert attr_of(html, "#v", "disabled") == ""
      assert attr_of(html, "#v-2", "disabled") == ""
      assert "opacity-50" in classes(html, "#v-slider")
    end

    test "an id is needed" do
      assert_raise ArgumentError, ~r/needs an :id/, fn -> render_slider(value: [1, 2]) end

      assert_raise ArgumentError, ~r/needs an :id/, fn ->
        render_slider(orientation: "vertical")
      end
    end
  end

  describe "vertical" do
    test "one handle is one named input, no group" do
      html =
        render_slider(id: "v", name: "v", value: 25, orientation: "vertical", "aria-label": "Low")

      assert attr_of(html, "#v", "aria-orientation") == "vertical"
      assert attr_of(html, "#v", "aria-label") == "Low"
      assert attr_of(html, "#v", "name") == "v"
      assert attr_of(html, "#v-slider", "role") == nil
      assert attr_of(html, "#v-slider", "style") == "--low: 0.25; --high: 0.25"
      assert "min-h-44" in classes(html, "#v-slider")
      assert "bottom-0" in classes(html, "[data-slot=slider-range]")
    end

    test "class sets another height" do
      classes =
        [id: "v", orientation: "vertical", class: "h-24 min-h-0"]
        |> render_slider()
        |> classes("#v-slider")

      assert "h-24" in classes
      refute "min-h-44" in classes
    end
  end

  describe "the examples" do
    alias MojaUI.Examples.Slider.{Basic, Disabled, Range, WithField}
    alias MojaUI.Examples.Slider.{Several, TwoHandles, Vertical}

    test "basic names its sliders, in English and in Kiswahili" do
      en = with_locale("en", fn -> render_component(Basic, id: "example") end)
      sw = with_locale("sw", fn -> render_component(Basic, id: "example") end)

      assert attr_of(en, "#example-volume", "aria-label") == "Volume"
      assert attr_of(sw, "#example-volume", "aria-label") == "Sauti"
      assert attr_of(en, "#example-steps", "step") == "25"
    end

    test "with_field shows a description and an error, in both languages" do
      en = with_locale("en", fn -> render_component(WithField, id: "example") end)
      sw = with_locale("sw", fn -> render_component(WithField, id: "example") end)

      assert attr_of(en, "#example-radius", "aria-invalid") == "true"
      assert attr_of(en, "#example-volume", "aria-invalid") == nil
      assert attr_of(en, "#example-volume", "aria-describedby") == "example-volume-description"
      assert en =~ "Pick at least 20."
      assert sw =~ "Chagua angalau 20."
    end

    test "range shows its value beside the slider, from the form" do
      html = with_locale("en", fn -> render_component(Range, id: "example") end)

      assert attr_of(html, "#example-budget", "value") == "250"
      assert attr_of(html, "#example-budget", "max") == "500"
      assert attr_of(html, "#example-budget", "step") == "10"
      assert attr_of(html, "output", "for") == "example-budget"
      assert html =~ ~r{<output[^>]*>\s*250\s*</output>}
    end

    test "every example is Kiswahili on request" do
      for module <- [Basic, Disabled, Range, WithField, TwoHandles, Several, Vertical] do
        en = with_locale("en", fn -> render_component(module, id: "example") end)
        sw = with_locale("sw", fn -> render_component(module, id: "example") end)
        assert en != sw, "#{inspect(module)} did not change with the locale"
      end
    end
  end

  describe "size, tone, marks and bubble" do
    test "a plain slider stays one native input" do
      refute render_slider(id: "v", value: 5) =~ ~s(data-slot="slider-thumb")
    end

    test "size and tone reach the thumb and the filled part, and the input keeps its id" do
      html = render_slider(id: "v", name: "v", value: 40, size: "lg", tone: "success")

      assert "bg-success" in classes(html, "[data-slot=slider-range]")
      thumb = classes(html, "[data-slot=slider-thumb]")
      assert "size-6" in thumb
      assert "border-success" in thumb
      refute "size-4" in thumb
      assert "[--thumb:1.5rem]" in classes(html, "#v-slider")
      assert attr_of(html, "#v", "name") == "v"
      assert attr_of(html, "#v", "value") == "40"
    end

    test "they need an id" do
      assert_raise ArgumentError, ~r/needs an :id/, fn -> render_slider(size: "sm") end
    end

    test "marks stand at their place, with a text when there is one" do
      html = render_slider(id: "v", min: 0, max: 50, marks: [10, {50, "Most"}])

      assert html =~ "--at: 0.2"
      assert html =~ "--at: 1.0"
      assert html =~ "Most"
      assert attr_of(html, "[data-slot=slider-mark]", "aria-hidden") == "true"
    end

    test "the bubble shows the number and suffix, which a screen reader hears from the input" do
      html = render_slider(id: "v", value: 40, bubble: "always", suffix: "%")

      assert html =~ ~r/slider-bubble[^>]*>\s*40%/
      assert attr_of(html, "#v", "aria-valuetext") == "40%"
      assert attr_of(html, "[data-slot=slider-bubble]", "aria-hidden") == "true"
      refute "opacity-0" in classes(html, "[data-slot=slider-bubble]")

      html = render_slider(id: "v", bubble: "active")
      assert html =~ ~r/slider-bubble[^>]*>\s*50</
      assert "opacity-0" in classes(html, "[data-slot=slider-bubble]")
      assert attr_of(html, "#v", "aria-valuetext") == nil
    end
  end
end
