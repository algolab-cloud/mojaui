defmodule MojaUIDocs.Components.HoverCardTest do
  use MojaUIDocs.ComponentCase, async: true

  import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

  @endpoint MojaUIDocsWeb.Endpoint

  alias MojaUI.Components.HoverCard

  defp render_card(opts \\ []) do
    assigns = %{
      text: Keyword.get(opts, :text, "Amani designs forms."),
      card: Keyword.get(opts, :card, []),
      content: Keyword.get(opts, :content, [])
    }

    rendered_to_string(~H"""
    <HoverCard.hover_card id="amani" {@card}>
      <HoverCard.hover_card_trigger>
        <a href="/people/amani">@amani</a>
      </HoverCard.hover_card_trigger>
      <HoverCard.hover_card_content {@content}>{@text}</HoverCard.hover_card_content>
    </HoverCard.hover_card>
    """)
  end

  describe "the wrapper" do
    test "is a UI SDK root with phx-update=ignore and the element keeps the id" do
      html = render_card()

      assert attr_of(html, "[data-moja-root]", "phx-update") == "ignore"
      assert attr_of(html, "[data-moja-root]", "data-moja-root") == "ignore"
      assert attr_of(html, "[data-moja-root]", "data-moja-id") == "amani"
      assert attr_of(html, "ui-hover-card", "id") == "amani"
      assert attr_of(html, "ui-hover-card", "data-moja-el") == ""
      assert "inline-flex" in classes(html, "[data-moja-root]")
    end

    test "its id carries a hash of the content, which changes with it" do
      id = attr_of(render_card(), "[data-moja-root]", "id")
      assert id =~ ~r/^amani-[0-9a-z]+$/
      assert attr_of(render_card(), "[data-moja-root]", "id") == id
      assert attr_of(render_card(text: "Other text"), "[data-moja-root]", "id") != id
      assert attr_of(render_card(text: "Other text"), "ui-hover-card", "id") == "amani"
    end

    test "open and on_open_change are on the wrapper" do
      html = render_card(card: [open: true, on_open_change: "card", target: "#panel"])

      assert attr_of(html, "[data-moja-root]", "data-moja-open") == "true"

      assert html |> attr_of("[data-moja-root]", "data-moja-on-open-change") |> JSON.decode!() ==
               [["push", %{"event" => "card", "target" => "#panel"}]]

      assert attr_of(render_card(), "[data-moja-root]", "data-moja-open") == "false"
    end
  end

  describe "delays" do
    test "700 ms to open and 300 ms to close by default, as shadcn" do
      html = render_card()
      assert attr_of(html, "ui-hover-card", "delay") == "700"
      assert attr_of(html, "ui-hover-card", "close-delay") == "300"
    end

    test "both can be set" do
      html = render_card(card: [delay: 0, close_delay: 150])
      assert attr_of(html, "ui-hover-card", "delay") == "0"
      assert attr_of(html, "ui-hover-card", "close-delay") == "150"
    end
  end

  describe "content" do
    test "shadcn's box, hidden until upgraded, bottom start 4 px by default" do
      html = render_card()
      content = classes(html, "ui-hover-card-content")

      for c <-
            ~w"z-50 m-0 w-64 origin-(--transform-origin) rounded-md border bg-popover p-4
               text-popover-foreground shadow-md" do
        assert c in content, "missing #{c}"
      end

      refute "outline-hidden" in content
      assert attr_of(html, "ui-hover-card-content", "hidden") == ""
      assert attr_of(html, "ui-hover-card-content", "side") == "bottom"
      assert attr_of(html, "ui-hover-card-content", "align") == "start"
      assert attr_of(html, "ui-hover-card-content", "side-offset") == "4"
    end

    test "the caller's class wins, and side and align are passed on" do
      html = render_card(content: [class: "w-80", side: "top", align: "center", side_offset: 8])
      content = classes(html, "ui-hover-card-content")

      assert "w-80" in content
      refute "w-64" in content
      assert attr_of(html, "ui-hover-card-content", "side") == "top"
      assert attr_of(html, "ui-hover-card-content", "align") == "center"
      assert attr_of(html, "ui-hover-card-content", "side-offset") == "8"
    end

    test "the trigger keeps the caller's link" do
      html = render_card()
      assert attr_of(html, "ui-hover-card-trigger > a", "href") == "/people/amani"
    end
  end

  describe "text" do
    test "the basic example in English and Kiswahili" do
      for {locale, text} <- [{"en", "Joined December 2021"}, {"sw", "Alijiunga Desemba 2021"}] do
        with_locale(locale, fn ->
          html = render_component(MojaUI.Examples.HoverCard.Basic, id: "example")
          assert html =~ text
        end)
      end
    end
  end

  describe "the delays example (a live component)" do
    test "the server opens and closes the card, and the person's change reaches it" do
      {:ok, view, _html} = live(build_conn(), "/examples/hover_card/delays?locale=en")

      html = view |> element("#hover-card-server-open") |> render_click()
      assert attr_of(html, "[data-moja-id=hover-card-server]", "data-moja-open") == "true"

      html = view |> element("#hover-card-server-close") |> render_click()
      assert attr_of(html, "[data-moja-id=hover-card-server]", "data-moja-open") == "false"

      html =
        render_hook(with_target(view, "#example"), "open-change", %{
          "id" => "hover-card-server",
          "open" => true
        })

      assert html =~ "The server sees the card open."
    end
  end

  test "a size replaces the width and the space" do
    for {size, width} <- [{"sm", "w-52"}, {"default", "w-64"}, {"lg", "w-80"}] do
      assigns = %{size: size}

      html =
        rendered_to_string(
          ~H|<HoverCard.hover_card_content size={@size}>x</HoverCard.hover_card_content>|
        )

      widths = for "w-" <> _ = class <- classes(html, "ui-hover-card-content"), do: class
      assert widths == [width]
    end

    assigns = %{}

    assert_raise ArgumentError, ~r/"xl"/, fn ->
      rendered_to_string(
        ~H|<HoverCard.hover_card_content size="xl">x</HoverCard.hover_card_content>|
      )
    end
  end
end
