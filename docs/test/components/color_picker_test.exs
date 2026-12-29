defmodule MojaUIDocs.Components.ColorPickerTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.ColorPicker

  defp picker(attrs) do
    render_component(&ColorPicker.color_picker/1, Keyword.put_new(attrs, :id, "c"))
  end

  defp all(html, selector, name),
    do: html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) |> LazyHTML.attribute(name)

  test "the four formats are read as the same colour" do
    for text <- [
          "#3b82f6",
          "3B82F6",
          "rgb(59, 130, 246)",
          "rgb(59 130 246)",
          "hsl(217.2 91.2% 59.8%)",
          "oklch(0.6231 0.188 259.81)",
          "oklch(62.31% 47% 259.81deg)"
        ] do
      assert ColorPicker.to_hex(text) == "#3b82f6", text
    end

    assert ColorPicker.to_hex("#fff8") == "#ffffff88"
    assert ColorPicker.to_hex("rgb(0 0 0 / .5)") == "#00000080"
    assert ColorPicker.to_hex("hsl(-120 100% 50%)") == "#0000ff"
  end

  test "what is no colour is no value" do
    for bad <- ["red", "#12", "rgb(1 2)", "rgb(1 2 3);x:y", "url(x)", "", nil, 5] do
      refute ColorPicker.valid?(bad)
      assert ColorPicker.to_hex(bad) == nil
      html = picker(value: bad)
      assert attr_of(html, "#c", "value") == ""
      assert attr_of(html, "#c-picker", "style") =~ "--colour: transparent"
    end
  end

  test "contrast is counted as in the WCAG" do
    assert_in_delta ColorPicker.contrast("#000", "#fff"), 21.0, 0.001
    assert_in_delta ColorPicker.contrast("#767676", "#fff"), 4.54, 0.01
    assert_in_delta ColorPicker.contrast("rgb(0 0 0 / 0%)", "#fff"), 1.0, 0.001
    assert_raise ArgumentError, fn -> ColorPicker.contrast("red", "#fff") end
  end

  test "the first look needs no script" do
    html = picker(value: "hsl(120 50% 40%)", variant: "inline", alpha: true)
    style = attr_of(html, "#c-picker", "style")
    assert style =~ "--hue: hsl(120.0 100% 50%)"
    assert style =~ "--sat: 0.6667"
    assert style =~ "--bright: 0.6"
    assert attr_of(html, "#c-hue", "value") == "120"
    assert attr_of(html, "#c-saturation", "value") == "67"
    assert attr_of(html, "#c-opacity", "value") == "100"
  end

  test "a popover with the colour and its text, or the panel in the page" do
    html = picker(value: "#3b82f6", name: "accent", label: "Accent")
    assert attr_of(html, "#c", "name") == "accent"
    assert attr_of(html, "#c-text", "data-part") == "shown"
    assert attr_of(html, "#c-popover-content #c-hue", "type") == "range"
    refute attr_of(picker(variant: "inline"), "#c-popover", "id")
    assert "sr-only" in classes(picker(trigger: "swatch"), "#c-text")
    # LiveView counts a `type="hidden"` as used from the start, and its error would show too soon.
    assert {attr_of(html, "#c", "type"), attr_of(html, "#c", "hidden")} == {"text", ""}
    # Only the hidden input is the form's.
    assert all(html, "input[name], select[name]", "id") == ["c"]
  end

  test "parts, formats and swatches" do
    html = picker(variant: "inline", parts: ["text"], formats: ["hex"])
    refute attr_of(html, "#c-hue", "id")
    refute attr_of(html, "#c-saturation", "id")
    refute attr_of(html, "#c-format", "id")
    assert attr_of(html, "#c-typed", "type") == "text"

    html =
      picker(variant: "inline", value: "#f00", swatches: [{"Red", "hsl(0 100% 50%)"}, "#0f0"])

    assert all(html, "[data-swatch]", "aria-label") == ["Red", "#0f0"]
    assert all(html, "[data-swatch]", "aria-pressed") == ["true", "false"]

    assert_raise ArgumentError, ~r/not a colour/, fn -> picker(swatches: ["red"]) end
    assert_raise ArgumentError, ~r/parts/, fn -> picker(parts: ["wheel"]) end
    assert_raise ArgumentError, ~r/formats/, fn -> picker(formats: ["lab"]) end
    assert_raise ArgumentError, ~r/needs an `id`/, fn -> picker(id: nil) end
  end

  test "a form field gives the name, the value and the error; a label names both" do
    form = to_form(%{"ink" => "#abc"}, as: "shop", errors: [ink: {"can't be blank", []}])
    html = picker(id: nil, field: form[:ink], "aria-describedby": nil)
    assert attr_of(html, "#shop_ink", "name") == "shop[ink]"
    assert attr_of(html, "#shop_ink", "value") == "#abc"
    assert attr_of(html, "#shop_ink-picker", "aria-invalid") == "true"
    assert attr_of(html, "#shop_ink-picker", "aria-labelledby") == "shop_ink-label"

    assert attr_of(html, "#shop_ink-popover-trigger-button", "aria-labelledby") ==
             "shop_ink-label shop_ink-text"
  end

  test "disabled reaches every control" do
    assert attr_of(picker(disabled: true), "fieldset", "disabled") == ""
    html = picker(disabled: true, variant: "inline", swatches: ["#fff"])
    assert attr_of(html, "#c", "disabled") == ""
    assert length(all(html, "input:not([disabled]), select:not([disabled])", "type")) == 0
  end

  test "the words, in English and in Kiswahili" do
    with_locale("en", fn ->
      assert picker([]) =~ "Choose a colour"
      assert attr_of(picker(variant: "inline"), "#c-hue", "aria-label") == "Hue"
    end)

    with_locale("sw", fn ->
      assert picker([]) =~ "Chagua rangi"
      assert attr_of(picker(variant: "inline"), "#c-hue", "aria-label") == "Aina ya rangi"
    end)
  end
end
