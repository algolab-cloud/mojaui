defmodule MojaUIDocs.Components.SwapTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Swap

  defp swap(value, effect \\ "slide") do
    assigns = %{value: value, effect: effect}

    rendered_to_string(~H"""
    <Swap.swap id="s" value={@value} effect={@effect}>
      <:item value={:one}>First</:item>
      <:item value="two">Second</:item>
      <:item value="three">Third</:item>
    </Swap.swap>
    """)
  end

  test "one item shows, and the others are there but hidden" do
    html = swap("one")
    assert html =~ "First" and html =~ "Third"
    assert length(Regex.scan(~r/ data-shown[ >]/, html)) == 1
    assert "invisible" in classes(html, "#s > span:last-child")
  end

  test "an item before the shown one stands above, a later one below" do
    html = swap("two")
    assert "-translate-y-2" in classes(html, "#s > span:first-child")
    assert "translate-y-2" in classes(html, "#s > span:last-child")
  end

  test "a value without an item raises with those there are" do
    assert_raise ArgumentError, ~r/no such item.*"one", "two", "three"/, fn -> swap("four") end
  end
end
