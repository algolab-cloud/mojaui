defmodule MojaUIDocs.Components.ToggleGroupTest do
  use MojaUIDocs.ComponentCase, async: true

  import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

  @endpoint MojaUIDocsWeb.Endpoint

  import MojaUI.Components.ToggleGroup

  defp render_group(assigns) do
    assigns =
      Map.merge(
        %{
          type: "single",
          value: nil,
          variant: "default",
          size: "default",
          on_change: nil,
          target: nil,
          label: "Period",
          day: "Day"
        },
        assigns
      )

    rendered_to_string(~H"""
    <.toggle_group
      id="period"
      type={@type}
      value={@value}
      variant={@variant}
      size={@size}
      on_change={@on_change}
      target={@target}
      label={@label}
      class="me-2"
    >
      <:item value="day">{@day}</:item>
      <:item value={:week} class="px-4">Week</:item>
      <:item value="month" disabled>Month</:item>
    </.toggle_group>
    """)
  end

  defp root(html), do: LazyHTML.query(LazyHTML.from_fragment(html), "[data-moja-root]")

  defp root_attr(html, name) do
    case LazyHTML.attribute(root(html), name) do
      [value] -> value
      [] -> nil
    end
  end

  describe "the wrapper" do
    test "a leaf: ignored, with the logical id, the element keeps the caller's id" do
      html = render_group(%{})
      assert root_attr(html, "data-moja-root") == "ignore"
      assert root_attr(html, "phx-update") == "ignore"
      assert root_attr(html, "data-moja-id") == "period"
      assert root_attr(html, "id") =~ ~r/^period-[0-9a-z]+$/
      assert attr_of(html, "ui-toggle-group", "id") == "period"
      assert attr_of(html, "ui-toggle-group", "data-moja-el") == ""
    end

    test "single: the value is sent as a one-item list, the wrapper marked single" do
      html = render_group(%{value: "day"})
      assert root_attr(html, "data-moja-value") == ~s(["day"])
      assert root_attr(html, "data-moja-single") == ""
      assert attr_of(html, "ui-toggle-group", "multiple") == nil

      html = render_group(%{value: nil})
      assert root_attr(html, "data-moja-value") == "[]"

      # Atoms are compared as strings.
      html = render_group(%{value: :week})
      assert root_attr(html, "data-moja-value") == ~s(["week"])
    end

    test "multiple: a list, not marked single" do
      html = render_group(%{type: "multiple", value: ["day", :week]})
      assert root_attr(html, "data-moja-value") == ~s(["day","week"])
      assert root_attr(html, "data-moja-single") == nil
      assert attr_of(html, "ui-toggle-group", "multiple") == ""
      assert attr_of(html, "ui-toggle-group", "default-value") == "day,week"
    end

    test "on_change becomes a push on the wrapper, with the target" do
      html = render_group(%{on_change: "period", target: "#panel"})
      [["push", push]] = JSON.decode!(root_attr(html, "data-moja-on-change"))
      assert push["event"] == "period"
      assert push["target"] == "#panel"
    end

    test "a new value keeps the wrapper id; new items remount it" do
      day = root_attr(render_group(%{value: "day"}), "id")
      week = root_attr(render_group(%{value: "week"}), "id")
      assert day == week

      renamed = root_attr(render_group(%{value: "day", day: "Today"}), "id")
      refute renamed == day

      outlined = root_attr(render_group(%{value: "day", variant: "outline"}), "id")
      refute outlined == day
    end
  end

  describe "items" do
    test "each item is a ui-toggle around a button, with its value" do
      html = render_group(%{value: "week"})
      assert attr_of(html, ~s(ui-toggle[value="day"] > button), "type") == "button"
      assert attr_of(html, ~s(ui-toggle[value="week"] > button), "aria-pressed") == "true"
      assert attr_of(html, ~s(ui-toggle[value="week"] > button), "data-pressed") == ""
      assert attr_of(html, ~s(ui-toggle[value="day"] > button), "aria-pressed") == "false"
      assert attr_of(html, ~s(ui-toggle[value="month"]), "disabled") == ""
      assert attr_of(html, ~s(ui-toggle[value="day"]), "disabled") == nil
      assert attr_of(html, "ui-toggle-group", "aria-label") == "Period"
    end

    test "shadcn's toggle shape: h-9 by default, sm and lg, joined in a row" do
      html = render_group(%{})
      button = classes(html, ~s(ui-toggle[value="day"] > button))

      for c <-
            ~w(inline-flex h-9 text-sm font-medium px-3 data-pressed:bg-accent
               data-pressed:text-accent-foreground hover:bg-muted rounded-none
               [ui-toggle:first-child>&]:rounded-s-md [ui-toggle:last-child>&]:rounded-e-md
               data-disabled:opacity-50 focus-visible:z-10) do
        assert c in button, "item lacks #{c}"
      end

      refute Enum.any?(button, &String.contains?(&1, "ring-ring/50"))
      refute "outline-none" in button
      refute Enum.any?(button, &String.contains?(&1, "rounded-l"))
      assert "px-4" in classes(html, ~s(ui-toggle[value="week"] > button))

      assert "h-8" in classes(render_group(%{size: "sm"}), "ui-toggle > button")
      assert "h-10" in classes(render_group(%{size: "lg"}), "ui-toggle > button")

      group = classes(html, "ui-toggle-group")
      assert "flex" in group
      assert "w-fit" in group
      assert "rounded-md" in group
      assert "me-2" in group
    end

    test "outline: bordered, with the inner borders dropped" do
      html = render_group(%{variant: "outline"})
      button = classes(html, "ui-toggle > button")

      for c <- ~w(border border-input shadow-none border-s-0 [ui-toggle:first-child>&]:border-s) do
        assert c in button, "outline item lacks #{c}"
      end
    end

    test "unknown variant, size or type raise" do
      for {key, bad} <- [variant: "ghost", size: "xl", type: "many"] do
        assert_raise ArgumentError, ~r/#{key}/, fn -> render_group(%{key => bad}) end
      end
    end

    test "an icon item: the Lucide icon in ui-toggle-icon, named by label" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.toggle_group id="sort">
          <:item value="up" icon="arrow-up" label="Sort ascending" />
          <:item value="shown" icon="eye">Visible</:item>
        </.toggle_group>
        """)

      assert attr_of(html, ~s(ui-toggle[value="up"] > button), "aria-label") == "Sort ascending"
      assert attr_of(html, ~s(ui-toggle[value="up"] ui-toggle-icon svg), "aria-hidden") == "true"
      assert attr_of(html, ~s(ui-toggle[value="shown"] > button), "aria-label") == nil
      assert html =~ "Visible"
    end

    test "an icon-only item without label raises, naming label" do
      assigns = %{}

      assert_raise ArgumentError, ~r/"up".*`label`/, fn ->
        rendered_to_string(~H"""
        <.toggle_group id="sort">
          <:item value="up" icon="arrow-up" />
        </.toggle_group>
        """)
      end
    end

    test "a disabled group" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.toggle_group id="g" disabled>
          <:item value="a">A</:item>
        </.toggle_group>
        """)

      assert attr_of(html, "ui-toggle-group", "disabled") == ""
    end
  end

  describe "text in the examples" do
    test "the icons example names its buttons in English" do
      with_locale("en", fn ->
        html = render_component(MojaUI.Examples.ToggleGroup.Icons, id: "example")
        assert attr_of(html, ~s(ui-toggle[value="up"] > button), "aria-label") == "Sort ascending"
        assert html =~ "Visible"
      end)
    end

    test "the icons example names its buttons in Kiswahili" do
      with_locale("sw", fn ->
        html = render_component(MojaUI.Examples.ToggleGroup.Icons, id: "example")

        assert attr_of(html, ~s(ui-toggle[value="up"] > button), "aria-label") ==
                 "Panga kwa kupanda"

        assert html =~ "Inaonekana"
      end)
    end
  end

  describe "the single example (a live component)" do
    test "the server sets the value; a person's choice reaches it" do
      {:ok, view, html} = live(build_conn(), "/examples/toggle_group/single?locale=en")
      assert root_attr(html, "data-moja-value") == ~s(["week"])

      view |> element("#toggle-group-single-set-month") |> render_click()
      html = render(view)
      assert root_attr(html, "data-moja-value") == ~s(["month"])

      html =
        render_hook(with_target(view, "#example"), "changed", %{
          "id" => "toggle-group-single",
          "value" => nil
        })

      assert root_attr(html, "data-moja-value") == "[]"
      assert html =~ ~r/id="toggle-group-single-changes"[^>]*>1</
    end
  end
end
