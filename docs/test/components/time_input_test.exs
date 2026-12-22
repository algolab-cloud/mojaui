defmodule MojaUIDocs.Components.TimeInputTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.TimeInput

  defp render_time(extra) do
    assigns = %{extra: Map.new(extra)}
    rendered_to_string(~H|<TimeInput.time_input id="at" {@extra} />|)
  end

  test "needs an id or a field" do
    assigns = %{}

    assert_raise ArgumentError, ~r/needs an `id`/, fn ->
      rendered_to_string(~H|<TimeInput.time_input name="at" />|)
    end
  end

  test "the parts of a 24 hour time, and the value it sends" do
    html = render_time(name: "at", value: "17:05")

    assert attr_of(html, "#at", "value") == "17"
    assert attr_of(html, "#at-minute", "value") == "05"
    assert attr_of(html, "#at-period", "value") == nil
    assert attr_of(html, "#at-value", "value") == "17:05"
    assert attr_of(html, "#at-value", "name") == "at"
    assert attr_of(html, "#at", "role") == "spinbutton"
    assert attr_of(html, "#at", "aria-valuemax") == "23"
  end

  test "a 12 hour clock shows 1 to 12 with AM or PM, and takes a Time" do
    html = render_time(value: ~T[00:30:00], hour_cycle: "12")

    assert attr_of(html, "#at", "value") == "12"
    assert attr_of(html, "#at-period", "value") == "AM"
    assert attr_of(html, "#at-value", "value") == "00:30"
  end

  test "text that is no time shows nothing" do
    assert attr_of(render_time(value: "25:00"), "#at-value", "value") == nil
  end

  test "bounds and step reach the hook, and the box is an input's" do
    html = render_time(min: "08:00", max: "17:00", minute_step: 15, class: "max-w-xs")

    assert attr_of(html, "#at-root", "data-min") == "08:00"
    assert attr_of(html, "#at-root", "data-max") == "17:00"
    assert attr_of(html, "#at-root", "data-step") == "15"
    box = classes(html, "[data-segments-box]")
    for class <- ~w(h-9 rounded-md border border-input max-w-xs), do: assert(class in box)
    assert attr_of(html, "#at-root", "phx-hook") =~ ~r/\.Segments$/
  end

  test "disabled and required go on the parts" do
    html = render_time(disabled: true, required: true)

    assert attr_of(html, "#at", "disabled") == ""
    assert attr_of(html, "#at-minute", "required") == ""
    assert attr_of(html, "#at-value", "disabled") == ""
  end

  test "names and messages in both languages" do
    with_locale("en", fn ->
      html = render_time(min: "08:00")
      assert attr_of(html, "#at", "aria-label") == "Hour"
      assert attr_of(html, "#at-root", "data-messages") =~ "Choose 08:00 or later."
    end)

    with_locale("sw", fn ->
      html = render_time(min: "08:00")
      assert attr_of(html, "#at-minute", "aria-label") == "Dakika"
      assert attr_of(html, "#at-root", "data-messages") =~ "Chagua 08:00 au baadaye."
    end)
  end

  test "a field gives id, name, value and errors once used" do
    assigns = %{form: to_form(%{"at" => "bad"}, as: "o", errors: [at: {"is invalid", []}])}
    html = rendered_to_string(~H|<TimeInput.time_input field={@form[:at]} />|)

    assert attr_of(html, "#o_at-value", "name") == "o[at]"
    assert attr_of(html, "#o_at", "aria-invalid") == "true"
  end
end
