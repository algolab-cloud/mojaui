defmodule MojaUIDocs.Components.PhoneInputTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.PhoneInput

  defp render_phone(extra) do
    assigns = %{extra: Map.new(extra)}
    rendered_to_string(~H|<PhoneInput.phone_input id="tel" {@extra} />|)
  end

  defp codes(html) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("ui-command-item")
    |> Enum.map(&(&1 |> LazyHTML.attribute("value") |> hd()))
  end

  test "needs an id or a field" do
    assigns = %{}

    assert_raise ArgumentError, ~r/needs an `id`/, fn ->
      rendered_to_string(~H|<PhoneInput.phone_input name="tel" />|)
    end
  end

  test "+255 is first and chosen" do
    html = render_phone([])

    assert hd(codes(html)) == "TZ"
    assert html =~ "+255"
  end

  test "the host sets the first country and the list" do
    assert hd(codes(render_phone(default_country: "UG"))) == "UG"
    assert codes(render_phone(countries: ~w(KE RW))) == ~w(KE RW)

    assert_raise ArgumentError, ~r/does not know the country "XX"/, fn ->
      render_phone(countries: ~w(XX))
    end
  end

  test "an E.164 value is shown in groups under its country" do
    html = render_phone(value: "+254712000111", name: "tel")

    assert attr_of(html, "#tel", "value") == "712 000 111"
    assert attr_of(html, "[data-phone-code]", "id") =~ "tel-code-"
    assert html =~ "+254"
    assert attr_of(html, "#tel-value", "value") == "+254712000111"
    assert attr_of(html, "#tel-value", "name") == "tel"
  end

  test "disabled goes on the field, and the box is an input's" do
    html = render_phone(disabled: true, class: "max-w-xs")

    assert attr_of(html, "#tel", "disabled") == ""
    box = classes(html, "#tel-root > div")
    for class <- ~w(h-9 rounded-md border border-input max-w-xs), do: assert(class in box)
  end

  test "text in both languages" do
    with_locale("en", fn ->
      html = render_phone([])
      assert html =~ "Search countries"
      assert attr_of(html, "#tel-root", "data-messages") =~ "have {count} digits"
    end)

    with_locale("sw", fn ->
      html = render_phone([])
      assert html =~ "Tafuta nchi"
      assert html =~ "Msimbo wa nchi"
    end)
  end

  describe "looks" do
    test "outline is the default and adds nothing" do
      assert render_look([]) == render_look(variant: "outline")
    end

    test "filled is a grey ground, underline one line in a colour that shows" do
      filled = classes(render_look(variant: "filled"), look_box())
      assert "bg-muted" in filled
      assert "border-transparent" in filled
      refute "bg-transparent" in filled
      refute "border-input" in filled

      underline = classes(render_look(variant: "underline"), look_box())
      assert "border-x-0" in underline
      assert "border-t-0" in underline
      assert "border-muted-foreground" in underline
      refute "shadow-xs" in underline
    end

    test "size lg is larger, and an unknown variant raises" do
      large = classes(render_look(size: "lg"), look_box())
      assert "h-10" in large
      refute "h-9" in large

      assert_raise ArgumentError, ~r/invalid value "loud" for attribute variant/, fn ->
        render_look(variant: "loud")
      end
    end
  end

  defp look_box, do: ~s([data-slot="phone-input"] > div)

  defp render_look(extra) do
    assigns = %{extra: Map.new(extra)}

    rendered_to_string(~H"""
    <PhoneInput.phone_input id="look" name="look" {@extra} />
    """)
  end
end
