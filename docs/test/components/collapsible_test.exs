defmodule MojaUIDocs.Components.CollapsibleTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Collapsible

  test "it is a details with a summary trigger and a content part" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.collapsible id="more" class="mt-2">
        <.collapsible_trigger>Show more</.collapsible_trigger>
        <.collapsible_content class="space-y-2">Three more</.collapsible_content>
      </.collapsible>
      """)

    assert attr_of(html, "details", "id") == "more"
    assert attr_of(html, "details", "data-slot") == "collapsible"
    assert "mt-2" in classes(html, "details")
    refute attr_of(html, "details", "open")

    assert attr_of(html, "summary", "data-slot") == "collapsible-trigger"
    assert "cursor-pointer" in classes(html, "summary")
    assert "list-none" in classes(html, "summary")
    refute attr_of(html, "summary", "phx-click")

    assert attr_of(html, "[data-slot=collapsible-content]", "class") == "space-y-2"
    assert html =~ "Three more"
  end

  test "open renders the open attribute" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.collapsible id="more" open>
        <.collapsible_trigger>Show</.collapsible_trigger>
      </.collapsible>
      """)

    assert attr_of(html, "details", "open") == ""
  end

  test "without on_open_change the browser owns the open state" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.collapsible id="more">
        <.collapsible_trigger>Show</.collapsible_trigger>
      </.collapsible>
      """)

    assert attr_of(html, "details", "phx-mounted") =~ "ignore_attrs"
  end

  test "with on_open_change the server owns it and the trigger pushes the new state" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.collapsible :let={c} id="more" open={false} on_open_change="toggle_more" target="#panel">
        <.collapsible_trigger {c}>Show</.collapsible_trigger>
      </.collapsible>
      """)

    refute attr_of(html, "details", "phx-mounted")
    assert attr_of(html, "summary", "phx-click") == "toggle_more"
    assert attr_of(html, "summary", "phx-target") == "#panel"
    assert attr_of(html, "summary", "phx-value-id") == "more"
    assert attr_of(html, "summary", "phx-value-open") == "true"

    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.collapsible :let={c} id="more" open on_open_change="toggle_more">
        <.collapsible_trigger {c}>Show</.collapsible_trigger>
      </.collapsible>
      """)

    assert attr_of(html, "details", "open") == ""
    assert attr_of(html, "summary", "phx-value-open") == "false"
  end

  test "on_open_change without an id raises, naming id" do
    assigns = %{}

    assert_raise ArgumentError, ~r/id/, fn ->
      rendered_to_string(~H"""
      <.collapsible on_open_change="x">
        <.collapsible_trigger>Show</.collapsible_trigger>
      </.collapsible>
      """)
    end
  end

  test "label becomes the aria-label of the trigger" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.collapsible id="more">
        <.collapsible_trigger label="Toggle details">x</.collapsible_trigger>
      </.collapsible>
      """)

    assert attr_of(html, "summary", "aria-label") == "Toggle details"
  end

  describe "examples read in both languages" do
    defp example(module), do: render_component(module, id: "example", tick: 0)

    test "basic, in English" do
      with_locale("en", fn ->
        html = example(MojaUI.Examples.Collapsible.Basic)
        assert html =~ "Show 3 more"
        assert html =~ "Show less"
      end)
    end

    test "basic, in Kiswahili" do
      with_locale("sw", fn ->
        html = example(MojaUI.Examples.Collapsible.Basic)
        assert html =~ "Onyesha 3 zaidi"
        refute html =~ "Show 3 more"
      end)
    end

    test "the server-owned example wires the trigger to its event" do
      with_locale("en", fn ->
        html = example(MojaUI.Examples.Collapsible.ServerOwned)
        assert attr_of(html, "#collapsible-server-trigger", "phx-click") == "open-change"
        assert attr_of(html, "#collapsible-server-trigger", "aria-label") == "Toggle details"
      end)
    end
  end

  test "the Kiswahili body file lists the attributes of every part" do
    sw = MojaUIDocs.SwDoc.load("collapsible")
    assert sw

    for {fun, attrs} <- [
          collapsible: ~w(id open on_open_change target class rest),
          collapsible_trigger: ~w(label for open on_open_change target class rest),
          collapsible_content: ~w(class rest)
        ],
        attr <- attrs do
      assert MojaUIDocs.SwDoc.attr_doc(sw, fun, attr), "collapsible.sw.md lacks #{fun} #{attr}"
    end
  end
end
