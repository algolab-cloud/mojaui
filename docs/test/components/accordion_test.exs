defmodule MojaUIDocs.Components.AccordionTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Accordion

  defp render_faq(opts \\ []) do
    assigns = %{
      type: Keyword.get(opts, :type, "single"),
      value: Keyword.get(opts, :value)
    }

    rendered_to_string(~H"""
    <.accordion :let={a} id="faq" type={@type} value={@value} class="mt-2">
      <.accordion_item {a} value="shipping">
        <.accordion_trigger>Is shipping free?</.accordion_trigger>
        <.accordion_content>Orders over 50 USD.</.accordion_content>
      </.accordion_item>
      <.accordion_item {a} value="returns">
        <.accordion_trigger>Can I return an item?</.accordion_trigger>
        <.accordion_content>Within 30 days.</.accordion_content>
      </.accordion_item>
    </.accordion>
    """)
  end

  test "the root carries its id, slot and type, and the caller's class" do
    html = render_faq()

    assert attr_of(html, "#faq", "data-slot") == "accordion"
    assert attr_of(html, "#faq", "data-type") == "single"
    assert "mt-2" in classes(html, "#faq")
  end

  test "single items share the group name, so one is open natively" do
    html = render_faq(type: "single")

    name = attr_of(html, "details:nth-of-type(1)", "name")
    assert name =~ ~r/^faq-\w+$/
    assert attr_of(html, "details:nth-of-type(2)", "name") == name
  end

  test "multiple drops the shared name" do
    html = render_faq(type: "multiple")

    refute attr_of(html, "details:nth-of-type(1)", "name")
    refute attr_of(html, "details:nth-of-type(2)", "name")
    assert attr_of(html, "#faq", "data-type") == "multiple"
  end

  test "value opens its item" do
    html = render_faq(value: "returns")

    assert attr_of(html, "[data-value=returns]", "open") == ""
    refute attr_of(html, "[data-value=shipping]", "open")
  end

  test "the ids and the group name change with value, and only then" do
    first = render_faq(value: "returns")
    same = render_faq(value: "returns")
    other = render_faq(value: "shipping")
    none = render_faq()

    id = &attr_of(&1, "[data-value=returns]", "id")
    name = &attr_of(&1, "[data-value=returns]", "name")

    assert id.(first) =~ ~r/^faq-\w+-returns$/
    assert id.(first) == id.(same)
    assert name.(first) == name.(same)
    assert id.(first) != id.(other)
    assert name.(first) != name.(other)
    assert id.(first) != id.(none)
  end

  test "a value as an atom works, and single keeps only the first of a list" do
    html = render_faq(value: :shipping)
    assert attr_of(html, "[data-value=shipping]", "open") == ""

    html = render_faq(value: ["shipping", "returns"])
    assert attr_of(html, "[data-value=shipping]", "open") == ""
    refute attr_of(html, "[data-value=returns]", "open")
  end

  test "multiple opens every listed item" do
    html = render_faq(type: "multiple", value: ["shipping", "returns"])

    assert attr_of(html, "[data-value=shipping]", "open") == ""
    assert attr_of(html, "[data-value=returns]", "open") == ""
  end

  test "the open state is ignored by later patches" do
    html = render_faq()

    assert attr_of(html, "[data-value=shipping]", "phx-mounted") =~ "ignore_attrs"
    assert attr_of(html, "[data-value=shipping]", "phx-mounted") =~ "open"
  end

  test "the item, trigger and content have the shadcn classes" do
    html = render_faq()

    item = classes(html, "details")
    assert "border-b" in item
    assert "last:border-b-0" in item
    assert "[&[open]>summary>svg[data-mark=chevron]]:rotate-180" in item

    trigger = classes(html, "summary")

    for class <- ~w(flex flex-1 items-start justify-between gap-4 rounded-md py-4 text-start
                    text-sm font-medium hover:underline cursor-pointer list-none) do
      assert class in trigger, "the trigger lacks #{class}"
    end

    assert attr_of(html, "[data-slot=accordion-content]", "class") =~ "text-sm"
    assert "pb-4" in classes(html, "[data-slot=accordion-content] > div")
  end

  test "the trigger is a summary with a Lucide chevron that turns and respects reduced motion" do
    html = render_faq()

    assert attr_of(html, "summary", "data-slot") == "accordion-trigger"
    assert html =~ ~s(d="m6 9 6 6 6-6")

    chevron = classes(html, "summary svg")
    assert "size-4" in chevron
    assert "transition-transform" in chevron
    assert "duration-(--motion-base)" in chevron
    assert attr_of(html, "summary svg", "aria-hidden") == "true"
  end

  test "an explicit open and id are kept" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.accordion_item id="solo" value="a" open>
        <.accordion_trigger>A</.accordion_trigger>
      </.accordion_item>
      """)

    assert attr_of(html, "#solo", "open") == ""
  end

  test "an unknown type raises with the allowed values" do
    assert_raise ArgumentError, ~r/"both".*type/s, fn -> render_faq(type: "both") end
  end

  test "no class uses the half-opacity ring, the old focus classes or a physical direction" do
    html = render_faq()

    for selector <- ["details", "summary", "summary svg", "[data-slot=accordion-content] > div"] do
      class = attr_of(html, selector, "class")
      refute class =~ "ring-ring/50"
      refute class =~ "outline-none"
      refute class =~ "text-left"
      refute class =~ ~r/(?<![\w-])(ml|mr|pl|pr|left|right)-/
    end
  end

  describe "examples read in both languages" do
    defp example(module), do: render_component(module, id: "example", tick: 0)

    test "basic, in English" do
      with_locale("en", fn ->
        html = example(MojaUI.Examples.Accordion.Basic)
        assert html =~ "How long does delivery take?"
        assert MojaUI.Examples.Accordion.Basic.title() == "Basic"
      end)
    end

    test "basic, in Kiswahili" do
      with_locale("sw", fn ->
        html = example(MojaUI.Examples.Accordion.Basic)
        assert html =~ "Uwasilishaji huchukua muda gani?"
        refute html =~ "How long does delivery take?"
        assert MojaUI.Examples.Accordion.Basic.title() == "Msingi"
      end)
    end

    test "the tick example shows the server's count" do
      with_locale("en", fn ->
        html = render_component(MojaUI.Examples.Accordion.Tick, id: "example", tick: 7)
        assert html =~ "Server updates: 7"
      end)
    end

    test "the server_value example opens the item the server holds" do
      with_locale("en", fn ->
        html = example(MojaUI.Examples.Accordion.ServerValue)
        assert attr_of(html, "[data-value=delivery]", "open") == ""
        assert html =~ "The server opens: delivery"
      end)
    end
  end

  test "the Kiswahili body file lists the attributes of every part" do
    sw = MojaUIDocs.SwDoc.load("accordion")
    assert sw

    for {fun, attrs} <- [
          accordion: ~w(id type value class rest),
          accordion_item: ~w(value open name group open_values id class rest),
          accordion_trigger: ~w(class rest),
          accordion_content: ~w(class rest)
        ],
        attr <- attrs do
      assert MojaUIDocs.SwDoc.attr_doc(sw, fun, attr), "accordion.sw.md lacks #{fun} #{attr}"
    end
  end
end
