defmodule MojaUIDocs.Components.StepperTest do
  use MojaUIDocs.ComponentCase, async: true
  import MojaUI.Components.Stepper

  defp steps(assigns) do
    assigns = Map.merge(%{value: 2, orientation: "horizontal"}, Map.new(assigns))

    rendered_to_string(~H"""
    <.stepper id="s" value={@value} orientation={@orientation}>
      <:step value="a" label="Account" />
      <:step value="b" label="Address" description="Street" patch="?b" />
      <:step value="c" label="Notes" optional />
    </.stepper>
    """)
  end

  defp states(html),
    do:
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query("li[data-state]")
      |> LazyHTML.attribute("data-state")

  test "done, current and still to do, by number or by value" do
    with_locale("en", fn ->
      assert states(steps(value: 2)) == ~w(done current todo)
      assert states(steps(value: "c")) == ~w(done done current)
      assert states(steps(value: 4)) == ~w(done done done)
      assert states(steps(value: "2")) == ~w(done current todo)
    end)
  end

  test "names, marks and links in English" do
    with_locale("en", fn ->
      html = steps([])
      assert attr_of(html, "#s", "aria-label") == "Steps"
      assert html =~ "<nav"
      assert attr_of(html, ~s(li[aria-current="step"]), "data-state") == "current"
      assert attr_of(html, "li a", "href") == "?b"
      assert html =~ "Optional"
      assert html =~ "Done:"
      assert html =~ "2 of 3"
      assert "max-sm:hidden" in classes(html, "ol")
      assert "sm:hidden" in classes(html, "[data-slot=stepper-compact]")
    end)
  end

  test "Kiswahili" do
    with_locale("sw", fn ->
      html = steps(value: 4)
      assert attr_of(html, "#s", "aria-label") == "Hatua"
      assert html =~ "3 kati ya 3"
      assert html =~ "Zote zimekamilika"
      assert html =~ "Si lazima"
    end)
  end

  test "down the page has no compact form, and no links means a group" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.stepper id="v" orientation="vertical">
        <:step label="One" error />
      </.stepper>
      """)

    assert attr_of(html, "#v", "role") == "group"
    refute html =~ "stepper-compact"
    assert attr_of(html, "li", "data-state") == "error"
    assert "border-destructive" in classes(html, "[data-slot=stepper-marker]")
  end

  test "an unknown orientation raises" do
    assert_raise ArgumentError, ~r/orientation/, fn -> steps(orientation: "up") end
  end
end
