defmodule MojaUIDocs.Components.LabelTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Label

  test "renders a native label for the control, with shadcn's classes" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Label.label for="email">Email</Label.label>
      """)

    assert attr_of(html, "label", "for") == "email"
    assert attr_of(html, "label", "data-slot") == "label"
    assert html =~ "Email"

    classes = classes(html, "label")

    for class <- ~w(flex items-center gap-2 text-sm leading-none font-medium select-none) do
      assert class in classes, "missing #{class}"
    end

    assert "peer-disabled:cursor-not-allowed" in classes
    assert "peer-disabled:opacity-50" in classes
    assert "group-data-[disabled=true]:opacity-50" in classes
    assert "group-data-[disabled=true]:pointer-events-none" in classes
  end

  test "the caller's class wins and is merged, and rest attributes are spread" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Label.label for="x" class="text-base mt-2" data-role="probe" id="l1">Name</Label.label>
      """)

    classes = classes(html, "label")
    assert "text-base" in classes
    refute "text-sm" in classes
    assert "mt-2" in classes
    assert attr_of(html, "label", "data-role") == "probe"
    assert attr_of(html, "label", "id") == "l1"
  end

  test "a caller can replace data-slot, and there is only one" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Label.label for="x" data-slot="field-label">Name</Label.label>
      """)

    assert attr_of(html, "label", "data-slot") == "field-label"
    assert length(Regex.scan(~r/data-slot=/, html)) == 1
  end

  test "a label without for is allowed, for a control inside it" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Label.label>Wrapped <input id="inner" /></Label.label>
      """)

    assert attr_of(html, "label", "for") == nil
    assert html =~ ~s(id="inner")
  end

  test "uses no physical direction utility and no bare radius" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Label.label for="x">Name</Label.label>
      """)

    refute Enum.any?(
             classes(html, "label"),
             &String.match?(&1, ~r/^(ml|mr|pl|pr|left|right)-|^text-(left|right)$|^rounded$/)
           )
  end

  describe "the basic example" do
    alias MojaUI.Examples.Label.Basic

    test "its text is English by default and Kiswahili on request" do
      with_locale("en", fn ->
        assert Basic.title() == "Label"
        html = render_component(Basic, id: "example")
        assert html =~ "Full name"
        assert attr_of(html, "label", "for") == "example-name"
        assert attr_of(html, "#example-name", "id") == "example-name"
      end)

      with_locale("sw", fn ->
        assert Basic.title() == "Lebo"
        html = render_component(Basic, id: "example")
        assert html =~ "Jina kamili"
        refute html =~ "Full name"
      end)
    end

    test "the second label sits in a disabled group beside a disabled input" do
      html = with_locale("en", fn -> render_component(Basic, id: "example") end)

      assert attr_of(html, ".group", "data-disabled") == "true"
      assert attr_of(html, "#example-phone", "disabled") == ""
    end
  end
end
