defmodule MojaUI.SDKTest do
  use ExUnit.Case, async: true

  import Phoenix.Component, only: [sigil_H: 2]
  import Phoenix.LiveViewTest

  alias MojaUI.SDK
  alias Phoenix.LiveView.JS

  # The opening tag of the element with this id, as a map of its attributes.
  # (The core has no HTML parser dependency; the markup here is simple.)
  defp root(html, id) do
    [tag] = Regex.run(~r/<[a-z-]+\s[^>]*\bid="#{id}"[^>]*>/, html)

    ~r/\s([a-zA-Z_:][-a-zA-Z0-9_:.]*)(?:="([^"]*)")?/
    |> Regex.scan(tag)
    |> Map.new(fn
      [_, name] -> {name, ""}
      [_, name, value] -> {name, unescape(value)}
    end)
  end

  defp unescape(value) do
    value
    |> String.replace("&quot;", ~s("))
    |> String.replace("&#39;", "'")
    |> String.replace("&lt;", "<")
    |> String.replace("&gt;", ">")
    |> String.replace("&amp;", "&")
  end

  defp attr(node, name), do: Map.get(node, name)

  describe "sdk_root/1 with strategy=\"ignore\"" do
    test "renders phx-update=ignore and the three data-moja attributes" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <SDK.sdk_root id="fruit" strategy="ignore" value="apple" open items={[%{value: "a", label: "A"}]}>
          <span data-moja-el>inner</span>
        </SDK.sdk_root>
        """)

      node = root(html, "fruit")
      assert attr(node, "phx-update") == "ignore"
      assert attr(node, "data-moja-root") == "ignore"
      assert attr(node, "data-moja-value") == "apple"
      assert attr(node, "data-moja-open") == "true"

      assert JSON.decode!(attr(node, "data-moja-items")) == %{
               "items" => [%{"value" => "a", "label" => "A"}]
             }

      assert html =~ "<span data-moja-el>inner</span>"
    end

    test "with no state the three attributes are still present, empty or false" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <SDK.sdk_root id="r" strategy="ignore"><span data-moja-el /></SDK.sdk_root>
        """)

      node = root(html, "r")
      assert attr(node, "data-moja-value") == ""
      assert attr(node, "data-moja-open") == "false"
      assert attr(node, "data-moja-items") == ""
      assert attr(node, "data-moja-on-change") == nil
    end
  end

  describe "sdk_root/1 with strategy=\"attrs\"" do
    test "renders no phx-update, and the same data-moja attributes" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <SDK.sdk_root id="confirm" strategy="attrs" open={false} class="contents" data-test="x">
          <span data-moja-el />
        </SDK.sdk_root>
        """)

      node = root(html, "confirm")
      assert attr(node, "phx-update") == nil
      refute html =~ "phx-update"
      assert attr(node, "data-moja-root") == "attrs"
      assert attr(node, "data-moja-open") == "false"
      assert attr(node, "data-moja-value") == ""
      assert attr(node, "data-moja-items") == ""
      assert attr(node, "class") == "contents"
      assert attr(node, "data-test") == "x"
    end

    test ~s(strategy takes only "ignore" and "attrs") do
      assert {:values, ~w(ignore attrs)} in attr_opts(:strategy)
    end
  end

  describe "ids" do
    test "the wrapper carries the logical id as data-moja-id" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <SDK.sdk_root id="fruit" strategy="ignore"><span data-moja-el /></SDK.sdk_root>
        """)

      assert attr(root(html, "fruit"), "data-moja-id") == "fruit"
    end

    test "remount hashes the DOM id; data-moja-id stays the logical id" do
      render = fn assigns ->
        rendered_to_string(~H"""
        <SDK.sdk_root id="fruit" strategy="ignore" remount={@remount}>
          <span data-moja-el />
        </SDK.sdk_root>
        """)
      end

      one = render.(%{remount: ["a", "b"]})
      two = render.(%{remount: ["a", "b", "c"]})
      [_, id_one] = Regex.run(~r/<div id="([^"]+)"/, one)
      [_, id_two] = Regex.run(~r/<div id="([^"]+)"/, two)

      assert id_one =~ ~r/^fruit-[0-9a-z]+$/
      refute id_one == id_two
      assert id_one == SDK.root_id("fruit", ["a", "b"])
      assert attr(root(one, id_one), "data-moja-id") == "fruit"
      assert attr(root(two, id_two), "data-moja-id") == "fruit"
      assert SDK.root_id("fruit", nil) == "fruit"
    end
  end

  describe "values and items" do
    test "atoms and numbers become strings, a list is JSON" do
      for {value, expected} <- [{:pear, "pear"}, {42, "42"}, {["a", :b], ~s(["a","b"])}] do
        assigns = %{value: value}

        html =
          rendered_to_string(~H"""
          <SDK.sdk_root id="v" strategy="ignore" value={@value}><span data-moja-el /></SDK.sdk_root>
          """)

        assert attr(root(html, "v"), "data-moja-value") == expected
      end
    end

    test "a searched list keeps its sequence number" do
      assigns = %{items: %{seq: 7, items: [%{value: "p-1", label: "Amani"}]}}

      html =
        rendered_to_string(~H"""
        <SDK.sdk_root id="s" strategy="ignore" items={@items}><span data-moja-el /></SDK.sdk_root>
        """)

      assert JSON.decode!(attr(root(html, "s"), "data-moja-items")) == %{
               "seq" => 7,
               "items" => [%{"value" => "p-1", "label" => "Amani"}]
             }
    end

    test "items of another shape raise" do
      assigns = %{}

      assert_raise ArgumentError, ~r/items/, fn ->
        rendered_to_string(~H"""
        <SDK.sdk_root id="s" strategy="ignore" items="nope"><span data-moja-el /></SDK.sdk_root>
        """)
      end
    end
  end

  describe "events" do
    test "an event name becomes a JS.push, with the target" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <SDK.sdk_root
          id="e"
          strategy="ignore"
          on_change="picked"
          on_open_change="toggled"
          target="#panel"
        >
          <span data-moja-el />
        </SDK.sdk_root>
        """)

      node = root(html, "e")

      assert JSON.decode!(attr(node, "data-moja-on-change")) == [
               ["push", %{"event" => "picked", "target" => "#panel"}]
             ]

      assert JSON.decode!(attr(node, "data-moja-on-open-change")) == [
               ["push", %{"event" => "toggled", "target" => "#panel"}]
             ]
    end

    test "a %JS{} is kept as it is" do
      assigns = %{js: JS.push("picked") |> JS.hide(to: "#hint")}

      html =
        rendered_to_string(~H"""
        <SDK.sdk_root id="e" strategy="attrs" on_change={@js}><span data-moja-el /></SDK.sdk_root>
        """)

      assert [["push", %{"event" => "picked"}], ["hide", %{"to" => "#hint"}]] =
               JSON.decode!(attr(root(html, "e"), "data-moja-on-change"))
    end

    test "anything else raises" do
      assigns = %{}

      assert_raise ArgumentError, ~r/on_change/, fn ->
        rendered_to_string(~H"""
        <SDK.sdk_root id="e" strategy="attrs" on_change={:picked}><span data-moja-el /></SDK.sdk_root>
        """)
      end
    end
  end

  describe "part_attrs/0" do
    test "is a phx-mounted JS.ignore_attributes with the M0-01 list" do
      assert %{"phx-mounted" => %JS{ops: [["ignore_attrs", %{attrs: attrs}]]}} =
               SDK.part_attrs()

      assert attrs ==
               ~w(role aria-* data-* tabindex popover open inert hidden style)

      assert SDK.ignored_attributes() == attrs
    end

    test "spreads onto a part as an encoded ignore_attributes command" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <div id="confirm-content" {SDK.part_attrs()}></div>
        """)

      assert [["ignore_attrs", %{"attrs" => attrs}]] =
               JSON.decode!(attr(root(html, "confirm-content"), "phx-mounted"))

      assert "style" in attrs and "aria-*" in attrs
    end
  end

  defp attr_opts(name) do
    SDK.__components__()
    |> Map.fetch!(:sdk_root)
    |> Map.fetch!(:attrs)
    |> Enum.find(&(&1.name == name))
    |> Map.fetch!(:opts)
  end
end
