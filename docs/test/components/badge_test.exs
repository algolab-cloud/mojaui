defmodule MojaUIDocs.Components.BadgeTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.{Badge, Icon}

  @variants ~w(default secondary destructive outline ghost link success warning info destructive-soft)

  # The class that tells each variant apart, from the shadcn/ui new-york v4 item.
  @variant_class %{
    "default" => "bg-primary",
    "secondary" => "bg-secondary",
    "destructive" => "bg-destructive",
    "outline" => "text-foreground",
    "ghost" => "[a&]:hover:bg-accent",
    "link" => "underline-offset-4",
    "success" => "bg-success/10",
    "warning" => "bg-warning/10",
    "info" => "bg-info/10",
    "destructive-soft" => "bg-destructive/10"
  }

  test "the default badge is a slightly rounded span with the shadcn shape classes" do
    assigns = %{}
    html = rendered_to_string(~H"<Badge.badge>New</Badge.badge>")
    classes = classes(html, "span")

    assert attr_of(html, "span", "data-slot") == "badge"
    assert attr_of(html, "span", "data-variant") == "default"
    assert "rounded-sm" in classes
    refute "rounded-full" in classes
    assert "border" in classes
    assert "border-transparent" in classes
    assert "px-2" in classes
    assert "py-0.5" in classes
    assert "text-xs" in classes
    assert "font-medium" in classes
    assert "bg-primary" in classes
    assert "text-primary-foreground" in classes
    assert "[&>svg]:size-3" in classes
    assert html =~ "New"
  end

  test "every variant renders its own class" do
    for variant <- @variants do
      assigns = %{variant: variant}
      html = rendered_to_string(~H|<Badge.badge variant={@variant}>x</Badge.badge>|)

      assert @variant_class[variant] in classes(html, "span"),
             "#{variant} lacks #{@variant_class[variant]}"

      assert attr_of(html, "span", "data-variant") == variant
    end
  end

  test "a soft variant colours its icon and keeps the text in the colour of the page" do
    for {variant, token} <- [
          {"success", "success"},
          {"warning", "warning"},
          {"info", "info"},
          {"destructive-soft", "destructive"}
        ] do
      classes = variant |> then(&Badge.badge_variants(variant: &1)) |> String.split()
      assert "text-foreground" in classes
      assert "[&>svg]:text-#{token}" in classes
      refute "text-#{token}" in classes
      refute "bg-#{token}" in classes
    end
  end

  test "an unknown variant raises with the allowed values" do
    assigns = %{}

    assert_raise ArgumentError, ~r/"loud".*variant/s, fn ->
      rendered_to_string(~H|<Badge.badge variant="loud">x</Badge.badge>|)
    end
  end

  test "the caller's class wins over the base classes" do
    assigns = %{}
    html = rendered_to_string(~H|<Badge.badge class="px-4 mt-2" id="b1">x</Badge.badge>|)
    classes = classes(html, "#b1")

    assert "px-4" in classes
    assert "mt-2" in classes
    refute "px-2" in classes
  end

  test "the text is not clipped: no truncating span, no leading-none, no line-height cap" do
    assigns = %{}
    html = rendered_to_string(~H|<Badge.badge>gyp</Badge.badge>|)

    # the label is a direct text child of the badge, with the badge's own line height
    assert html =~ ~r/<span[^>]*>\s*gyp\s*<\/span>/
    refute html =~ "truncate"
    refute html =~ "leading-none"
    refute html =~ "line-clamp"
    # overflow-hidden stays (shadcn's), so the line box must be taller than the glyphs
    assert "overflow-hidden" in classes(html, "span")
    assert "text-xs" in classes(html, "span")
  end

  test "product status words are not part of the component" do
    assigns = %{}

    assert_raise ArgumentError, fn ->
      rendered_to_string(~H|<Badge.badge variant="successful">x</Badge.badge>|)
    end
  end

  test "an icon inside is a direct child, and sized by the badge" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Badge.badge id="b2"><Icon.icon name="circle-check" />Verified</Badge.badge>
      """)

    assert [_] = LazyHTML.from_fragment(html) |> LazyHTML.query("#b2 > svg") |> Enum.to_list()
    assert html =~ "Verified"
  end

  test "navigate, patch and href render a link with the badge classes" do
    assigns = %{}

    html = rendered_to_string(~H|<Badge.badge navigate="/payments">x</Badge.badge>|)
    assert attr_of(html, "a", "data-phx-link") == "redirect"
    assert attr_of(html, "a", "href") == "/payments"
    assert attr_of(html, "a", "data-slot") == "badge"
    assert "rounded-sm" in classes(html, "a")
    assert "[a&]:hover:bg-primary/90" in classes(html, "a")
    refute html =~ "<span"

    html = rendered_to_string(~H|<Badge.badge patch="/list?page=2">x</Badge.badge>|)
    assert attr_of(html, "a", "data-phx-link") == "patch"

    html = rendered_to_string(~H|<Badge.badge href="/docs" target="_blank">x</Badge.badge>|)
    assert attr_of(html, "a", "href") == "/docs"
    assert attr_of(html, "a", "target") == "_blank"
    refute attr_of(html, "a", "data-phx-link")
  end

  test "badge_variants/1 returns the classes of the component" do
    alias MojaUI.Components.Badge
    assert Badge.badge_variants() =~ "bg-primary"
    assert Badge.badge_variants(variant: "outline") =~ "text-foreground"
    assert_raise ArgumentError, ~r/variant/, fn -> Badge.badge_variants(variant: "loud") end
  end

  test "text in English and in Kiswahili is the caller's own" do
    for {locale, text} <- [{"en", "Overdue"}, {"sw", "Imechelewa"}] do
      with_locale(locale, fn ->
        assigns = %{text: text}
        html = rendered_to_string(~H|<Badge.badge variant="destructive">{@text}</Badge.badge>|)
        assert html =~ text
        refute html =~ "sr-only"
      end)
    end
  end

  test "no class uses the half-opacity ring, the old focus classes or a physical direction" do
    for variant <- @variants do
      assigns = %{variant: variant}
      html = rendered_to_string(~H|<Badge.badge variant={@variant}>x</Badge.badge>|)
      class = attr_of(html, "span", "class")
      refute class =~ "ring-ring/50"
      refute class =~ "focus-visible:ring"
      refute class =~ "focus-visible:border-ring"
      refute class =~ "outline-none"
      refute class =~ ~r/(?<![\w-])(ml|mr|pl|pr|left|right)-/
      refute class =~ ~r/rounded(?![-\w])/
    end
  end

  test "the Kiswahili body file lists the attributes of the component" do
    sw = MojaUIDocs.SwDoc.load("badge")
    assert sw

    for attr <- ~w(variant navigate patch href class rest inner_block) do
      assert MojaUIDocs.SwDoc.attr_doc(sw, :badge, attr), "badge.sw.md lacks #{attr}"
    end
  end

  test "a dot takes the colour of the status, and only a pulsing one moves" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <MojaUI.Components.Badge.badge id="p" variant="success" dot="pulse">
        On
      </MojaUI.Components.Badge.badge>
      <MojaUI.Components.Badge.badge id="s" dot="still">On</MojaUI.Components.Badge.badge>
      """)

    assert "text-success" in classes(html, "#p [data-slot=badge-dot]")
    assert "motion-reduce:hidden" in classes(html, "#p [data-slot=badge-dot] > span")
    refute html =~ ~r/id="s".*animate-ping/s
  end
end
