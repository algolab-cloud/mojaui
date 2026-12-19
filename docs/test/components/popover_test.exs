defmodule MojaUIDocs.Components.PopoverTest do
  use MojaUIDocs.ComponentCase, async: true

  import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

  @endpoint MojaUIDocsWeb.Endpoint

  import MojaUI.Components.Popover

  @ignored ~w(role aria-* data-* tabindex popover open inert hidden style)

  defp render_popover(assigns) do
    assigns =
      Map.merge(%{open: false, on_open_change: nil, target: nil, content: []}, assigns)

    rendered_to_string(~H"""
    <.popover id="dims" open={@open} on_open_change={@on_open_change} target={@target} class="me-2">
      <.popover_trigger for="dims">Open popover</.popover_trigger>
      <.popover_anchor for="dims"><span>Anchor</span></.popover_anchor>
      <.popover_content for="dims" {@content}>
        <.popover_header>
          <.popover_title for="dims">Dimensions</.popover_title>
          <.popover_description for="dims">Set the dimensions.</.popover_description>
        </.popover_header>
        <p>Body</p>
        <.popover_close for="dims"><button type="button">Done</button></.popover_close>
      </.popover_content>
    </.popover>
    """)
  end

  # The `ignore_attrs` command a part's `phx-mounted` carries, decoded.
  defp ignore_ops(html, selector) do
    html
    |> attr_of(selector, "phx-mounted")
    |> JSON.decode!()
    |> Enum.filter(fn [op, _] -> op == "ignore_attrs" end)
    |> Enum.map(fn [_, args] -> args end)
  end

  describe "ids" do
    test "every part derives its id from the root id" do
      html = render_popover(%{})

      for id <-
            ~w(dims dims-popover dims-trigger dims-trigger-button dims-anchor dims-content
               dims-title dims-description dims-close) do
        assert attr_of(html, "##{id}", "id") == id, "no element with id #{id}"
      end

      assert attr_of(html, "ui-popover", "id") == "dims-popover"
      assert attr_of(html, "ui-popover-trigger > button", "id") == "dims-trigger-button"
      assert attr_of(html, "ui-popover-content", "id") == "dims-content"
      assert attr_of(html, "ui-popover-title", "id") == "dims-title"
      assert attr_of(html, "ui-popover-description", "id") == "dims-description"
      assert attr_of(html, "ui-popover-close", "id") == "dims-close"
    end

    test "a second close part takes its own id" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.popover_close for="dims" id="dims-save"><button>Save</button></.popover_close>
        """)

      assert attr_of(html, "ui-popover-close", "id") == "dims-save"
    end
  end

  describe "server state" do
    test "data-moja-open follows open, on the plain wrapper" do
      closed = render_popover(%{open: false})
      open = render_popover(%{open: true})

      assert attr_of(closed, "div#dims", "data-moja-open") == "false"
      assert attr_of(open, "div#dims", "data-moja-open") == "true"
      assert attr_of(open, "div#dims", "data-moja-root") == "attrs"
      assert attr_of(open, "ui-popover", "data-moja-open") == nil
      # The wrapper is not ignored: the server keeps patching the content.
      assert attr_of(open, "div#dims", "phx-update") == nil
      assert attr_of(open, "ui-popover", "data-moja-el") == ""
    end

    test "on_open_change becomes a push on the wrapper, with the target" do
      html = render_popover(%{on_open_change: "open-change", target: "#panel"})

      assert html |> attr_of("div#dims", "data-moja-on-open-change") |> JSON.decode!() ==
               [["push", %{"event" => "open-change", "target" => "#panel"}]]

      assert attr_of(render_popover(%{}), "div#dims", "data-moja-on-open-change") == nil
    end

    test "the root's class is merged onto the wrapper" do
      assert classes(render_popover(%{}), "div#dims") == ~w(contents me-2)
    end
  end

  describe "the attrs strategy" do
    test "every UI SDK part and the button it binds carry the ignore list" do
      html = render_popover(%{})

      for selector <-
            ~w(ui-popover ui-popover-trigger #dims-trigger-button ui-popover-content
               ui-popover-title ui-popover-description) do
        assert [%{"attrs" => attrs} | _] = ignore_ops(html, selector), selector
        assert attrs == @ignored, selector
        assert "style" in attrs
      end
    end

    test "a close part also protects the caller's button inside it" do
      assert ignore_ops(render_popover(%{}), "#dims-close") == [
               %{"attrs" => @ignored},
               %{"attrs" => @ignored, "to" => %{"inner" => ":scope > button, :scope > a"}}
             ]
    end

    test "the content is hidden until UI SDK upgrades it" do
      assert attr_of(render_popover(%{open: true}), "ui-popover-content", "hidden") == ""
    end
  end

  describe "placement" do
    test "bottom, start, 4 px by default" do
      html = render_popover(%{})
      assert attr_of(html, "ui-popover-content", "side") == "bottom"
      assert attr_of(html, "ui-popover-content", "align") == "start"
      assert attr_of(html, "ui-popover-content", "side-offset") == "4"
      assert attr_of(html, "ui-popover-content", "align-offset") == "0"
      assert attr_of(html, "ui-popover-content", "anchor") == nil
    end

    test "side, align, offsets and the anchor are passed to UI SDK" do
      html =
        render_popover(%{
          content: [side: "right", align: "end", side_offset: 8, align_offset: -4, anchor: true]
        })

      assert attr_of(html, "ui-popover-content", "side") == "right"
      assert attr_of(html, "ui-popover-content", "align") == "end"
      assert attr_of(html, "ui-popover-content", "side-offset") == "8"
      assert attr_of(html, "ui-popover-content", "align-offset") == "-4"
      assert attr_of(html, "ui-popover-content", "anchor") == "#dims-anchor"
      assert attr_of(html, "#dims-anchor", "data-slot") == "popover-anchor"
    end
  end

  describe "classes" do
    test "content: shadcn's box, the caller's class wins" do
      content = classes(render_popover(%{content: [class: "w-80"]}), "ui-popover-content")

      for c <-
            ~w"z-50 m-0 w-80 origin-(--transform-origin) rounded-md border bg-popover p-4
               text-popover-foreground shadow-md" do
        assert c in content, "missing #{c}"
      end

      refute "w-72" in content
      refute "outline-hidden" in content
      refute "outline-none" in content
      refute Enum.any?(content, &String.contains?(&1, "ring"))
    end

    test "the default content width is w-72" do
      assert "w-72" in classes(render_popover(%{}), "ui-popover-content")
    end

    test "header, title and description" do
      html = render_popover(%{})

      assert classes(html, "[data-slot=popover-header]") == ~w(flex flex-col gap-1 text-sm)
      assert ~w(font-medium) -- classes(html, "ui-popover-title") == []
      assert ~w(text-muted-foreground) -- classes(html, "ui-popover-description") == []
    end

    test "the trigger is an outline button by default, h-9 rounded-md" do
      html = render_popover(%{})
      trigger = classes(html, "#dims-trigger-button")

      assert attr_of(html, "#dims-trigger-button", "type") == "button"

      for c <- ~w(h-9 rounded-md border bg-background), do: assert(c in trigger, c)
    end

    test "an icon-only trigger needs a label" do
      assigns = %{}

      assert_raise ArgumentError, ~r/label/, fn ->
        rendered_to_string(~H"""
        <.popover_trigger for="x" size="icon">+</.popover_trigger>
        """)
      end

      html =
        rendered_to_string(~H"""
        <.popover_trigger for="x" size="icon" label="Settings">+</.popover_trigger>
        """)

      assert attr_of(html, "#x-trigger-button", "aria-label") == "Settings"
    end
  end

  describe "text" do
    test "the basic example in English and Kiswahili" do
      for {locale, trigger, title} <- [
            {"en", "Open popover", "Dimensions"},
            {"sw", "Fungua kidirisha", "Vipimo"}
          ] do
        with_locale(locale, fn ->
          html = render_component(MojaUI.Examples.Popover.Basic, id: "example")
          assert text_of(html, "#popover-basic-trigger-button") =~ trigger
          assert text_of(html, "#popover-basic-title") =~ title
        end)
      end
    end
  end

  describe "the form example (a live component)" do
    test "validates as the person types and closes on a valid submit" do
      {:ok, view, _html} = live(build_conn(), "/examples/popover/form?locale=en")

      html =
        view
        |> element("#popover-form-form")
        |> render_change(%{"label" => %{"name" => "a"}})

      assert html =~ "A label needs at least 2 characters."
      assert attr_of(html, "#popover-form-name", "aria-invalid") == "true"

      html =
        view
        |> element("#popover-form-form")
        |> render_submit(%{"label" => %{"name" => "Urgent"}})

      refute html =~ "A label needs at least 2 characters."
      assert html =~ "Saved the label Urgent."
      assert attr_of(html, "div#popover-form", "data-moja-open") == "false"
    end

    test "a person's open or close reaches the server" do
      {:ok, view, _html} = live(build_conn(), "/examples/popover/form?locale=en")
      target = with_target(view, "#example")

      html = render_hook(target, "open-change", %{"id" => "popover-form", "open" => true})
      assert attr_of(html, "div#popover-form", "data-moja-open") == "true"
      assert html =~ "The server sees the popover open."

      html = render_hook(target, "open-change", %{"id" => "popover-form", "open" => false})
      assert attr_of(html, "div#popover-form", "data-moja-open") == "false"
    end

    test "the server opens it in the server_open example" do
      {:ok, view, _html} = live(build_conn(), "/examples/popover/server_open?locale=en")

      html = view |> element("#popover-server-open") |> render_click()
      assert attr_of(html, "div#popover-server", "data-moja-open") == "true"

      html = view |> element("#popover-server-close") |> render_click()
      assert attr_of(html, "div#popover-server", "data-moja-open") == "false"
    end
  end

  defp text_of(html, selector) do
    html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) |> LazyHTML.text()
  end
end
