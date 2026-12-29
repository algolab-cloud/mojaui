defmodule MojaUIDocs.Components.AnimatedNumberTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.AnimatedNumber

  defp number(value) do
    assigns = %{value: value}

    rendered_to_string(
      ~H|<AnimatedNumber.animated_number id="n" value={@value} class="text-3xl" />|
    )
  end

  defp digits(html),
    do: Regex.scan(~r/data-digit="(\d)"/, html, capture: :all_but_first) |> List.flatten()

  test "the whole number is the text; the digits are hidden from a screen reader" do
    html = number(1204)
    assert html =~ ~s(<span class="sr-only">1,204</span>)
    assert attr_of(html, "#n-marks", "aria-hidden") == "true"
    assert digits(html) == ~w(4 0 2 1)
    assert "text-3xl" in classes(html, "#n")
  end

  test "each digit stands at its place in the column" do
    html = number(7)
    assert attr_of(html, "[data-digit]", "style") == "translate: 0 -70%"
    assert "duration-(--motion-slow)" in classes(html, "[data-digit]")
  end

  test "a digit keeps its id when one is added in front" do
    assert number(99) =~ ~s(id="n-0d")
    html = number(100)
    for id <- ~w(n-0d n-1d n-2d), do: assert(html =~ ~s(id="#{id}"))
  end

  test "text keeps its marks, a negative its sign, and nil is a dash" do
    assert digits(number("98.4%")) == ~w(4 8 9)
    assert number("98.4%") =~ ~s(<span class="sr-only">98.4%</span>)
    assert number(-1500) =~ ~s(<span class="sr-only">-1,500</span>)
    assert number(nil) =~ ~s(<span class="sr-only">—</span>)
  end
end
