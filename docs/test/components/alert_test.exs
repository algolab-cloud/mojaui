defmodule MojaUIDocs.Components.AlertTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.{Alert, Icon}

  defp render_alert(variant \\ "default", extra \\ []) do
    assigns = %{variant: variant, extra: extra}

    rendered_to_string(~H"""
    <Alert.alert variant={@variant} id="a1" {@extra}>
      <:icon><Icon.icon name="info" /></:icon>
      <Alert.alert_title>Heads up</Alert.alert_title>
      <Alert.alert_description>Add components to your app.</Alert.alert_description>
    </Alert.alert>
    """)
  end

  test "the default alert is a polite status with the shadcn shape classes" do
    html = render_alert()
    classes = classes(html, "#a1")

    assert attr_of(html, "#a1", "role") == "status"
    assert attr_of(html, "#a1", "data-slot") == "alert"
    assert attr_of(html, "#a1", "data-variant") == "default"
    assert "rounded-lg" in classes
    assert "border" in classes
    assert "px-4" in classes
    assert "py-3" in classes
    assert "grid" in classes
    assert "bg-card" in classes
    assert "text-card-foreground" in classes
    assert "has-[>svg]:grid-cols-[calc(var(--spacing)*4)_1fr]" in classes
    refute "text-destructive" in classes
  end

  test "a destructive alert is role alert and takes the destructive colour" do
    html = render_alert("destructive")
    classes = classes(html, "#a1")

    assert attr_of(html, "#a1", "role") == "alert"
    assert attr_of(html, "#a1", "data-variant") == "destructive"
    assert "text-destructive" in classes
    assert "*:data-[slot=alert-description]:text-destructive" in classes
  end

  test "role can be chosen by the caller, once" do
    html = render_alert("default", role: "alert")
    assert attr_of(html, "#a1", "role") == "alert"
    assert length(String.split(html, ~s( role=\"))) == 2

    html = render_alert("destructive", role: "status")
    assert attr_of(html, "#a1", "role") == "status"
  end

  test "the title and the description are parts in the second column" do
    html = render_alert()

    assert attr_of(html, ~s([data-slot="alert-title"]), "class") =~ "col-start-2"
    assert "font-medium" in classes(html, ~s([data-slot="alert-title"]))
    assert "col-start-2" in classes(html, ~s([data-slot="alert-description"]))
    assert "text-muted-foreground" in classes(html, ~s([data-slot="alert-description"]))
    assert html =~ "Heads up"
    assert html =~ "Add components to your app."
  end

  test "the icon is a direct child of the alert, before the text, and hidden from assistive tech" do
    html = render_alert()
    tree = LazyHTML.from_fragment(html)
    assert [_] = LazyHTML.query(tree, "#a1 > svg[aria-hidden=\"true\"]") |> Enum.to_list()

    {svg, _} = :binary.match(html, "<svg")
    {title, _} = :binary.match(html, "Heads up")
    assert svg < title
  end

  test "without an icon there is no svg" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Alert.alert id="a2">
        <Alert.alert_title>Saved</Alert.alert_title>
      </Alert.alert>
      """)

    refute html =~ "<svg"
    assert attr_of(html, "#a2", "role") == "status"
  end

  test "the caller's class wins and the rest is spread" do
    html = render_alert("default", class: "w-96 py-5", "data-test": "x")
    classes = classes(html, "#a1")

    assert "w-96" in classes
    assert "py-5" in classes
    refute "py-3" in classes
    assert attr_of(html, "#a1", "data-test") == "x"
  end

  test "success, warning and info are a polite tint with text in the colour of the page" do
    for variant <- ~w(success warning info) do
      html = render_alert(variant)
      classes = classes(html, "#a1")
      assert attr_of(html, "#a1", "role") == "status"
      assert "bg-#{variant}/5" in classes
      assert "[&>svg]:text-#{variant}" in classes
      assert "text-foreground" in classes
      assert "*:data-[slot=alert-description]:text-foreground" in classes
      refute "bg-card" in classes
    end
  end

  test "an unknown variant raises with the allowed values" do
    assigns = %{}

    assert_raise ArgumentError, ~r/"loud".*variant/s, fn ->
      rendered_to_string(~H|<Alert.alert variant="loud">x</Alert.alert>|)
    end
  end

  test "alert_variants/1 returns the classes of the component" do
    assert Alert.alert_variants() =~ "bg-card"
    assert Alert.alert_variants(variant: "destructive") =~ "text-destructive"
    assert_raise ArgumentError, ~r/variant/, fn -> Alert.alert_variants(variant: "loud") end
  end

  test "it reads in English and in Kiswahili as the caller writes it, and has no text of its own" do
    for {locale, title} <- [{"en", "Payment failed"}, {"sw", "Malipo hayakufanikiwa"}] do
      with_locale(locale, fn ->
        assigns = %{title: title}

        html =
          rendered_to_string(~H"""
          <Alert.alert variant="destructive" id="a3">
            <Alert.alert_title>{@title}</Alert.alert_title>
          </Alert.alert>
          """)

        assert html =~ title
        assert attr_of(html, "#a3", "role") == "alert"
        refute html =~ "sr-only"
      end)
    end
  end

  test "no class uses the half-opacity ring, a physical direction or a bare radius" do
    for variant <- ~w(default destructive success warning info) do
      class = attr_of(render_alert(variant), "#a1", "class")
      refute class =~ "ring-ring/50"
      refute class =~ "outline-none"
      refute class =~ ~r/(?<![\w-])(ml|mr|pl|pr|left|right)-/
      refute class =~ ~r/rounded(?![-\w])/
    end
  end

  test "the Kiswahili body file lists the attributes of every part" do
    sw = MojaUIDocs.SwDoc.load("alert")
    assert sw

    for {fun, attrs} <- [
          alert: ~w(variant role class rest icon inner_block),
          alert_title: ~w(class rest),
          alert_description: ~w(class rest)
        ],
        attr <- attrs do
      assert MojaUIDocs.SwDoc.attr_doc(sw, fun, attr), "alert.sw.md lacks #{fun} #{attr}"
    end
  end

  test "dismissible draws a named button and tells the server; it needs an id" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <MojaUI.Components.Alert.alert id="a" dismissible on_dismiss="gone">
        Text
      </MojaUI.Components.Alert.alert>
      """)

    assert attr_of(html, "[data-slot=alert-close]", "aria-label") == "Close"
    click = attr_of(html, "[data-slot=alert-close]", "phx-click")
    assert click =~ "hide"
    assert click =~ "gone"

    assert_raise ArgumentError, ~r/needs an `id`/, fn ->
      rendered_to_string(~H"""
      <MojaUI.Components.Alert.alert dismissible>Text</MojaUI.Components.Alert.alert>
      """)
    end
  end
end
