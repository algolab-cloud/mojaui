defmodule MojaUIDocs.Components.SheetTest do
  use MojaUIDocs.ComponentCase, async: true

  import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

  @endpoint MojaUIDocsWeb.Endpoint

  import MojaUI.Components.Sheet

  @ignored ~w(role aria-* data-* tabindex popover open inert hidden style)

  defp render_sheet(assigns) do
    assigns =
      Map.merge(%{open: false, on_open_change: nil, target: nil, side: "end"}, assigns)

    rendered_to_string(~H"""
    <.sheet
      id="filters"
      side={@side}
      open={@open}
      on_open_change={@on_open_change}
      target={@target}
      class="me-2"
    >
      <.sheet_trigger for="filters" variant="outline">Filters</.sheet_trigger>
      <.sheet_content for="filters" class="sm:max-w-md">
        <.sheet_header>
          <.sheet_title for="filters">Filters</.sheet_title>
          <.sheet_description for="filters">Narrow the list.</.sheet_description>
        </.sheet_header>
        <p>Body</p>
        <.sheet_footer>
          <.sheet_close for="filters"><button type="button">Done</button></.sheet_close>
        </.sheet_footer>
      </.sheet_content>
    </.sheet>
    """)
  end

  defp ignore_ops(html, selector) do
    html
    |> attr_of(selector, "phx-mounted")
    |> JSON.decode!()
    |> Enum.filter(fn [op, _] -> op == "ignore_attrs" end)
    |> Enum.map(fn [_, args] -> args end)
  end

  describe "ids and side" do
    test "every part derives its id from the root id" do
      html = render_sheet(%{})

      for id <-
            ~w(filters filters-sheet filters-trigger filters-trigger-button filters-backdrop
               filters-viewport filters-content filters-title filters-description filters-close
               filters-close-x filters-close-x-button) do
        assert attr_of(html, "##{id}", "id") == id, "no element with id #{id}"
      end
    end

    test "the sheet is UI SDK's drawer with a side, end by default" do
      html = render_sheet(%{})
      assert attr_of(html, "ui-drawer", "id") == "filters-sheet"
      assert attr_of(html, "ui-drawer", "side") == "end"

      for side <- ~w(start end top bottom) do
        assert attr_of(render_sheet(%{side: side}), "ui-drawer", "side") == side
      end
    end

    test "the content sits in a server-rendered viewport" do
      html = render_sheet(%{})
      assert attr_of(html, "ui-drawer-viewport > ui-drawer-content", "id") == "filters-content"
    end
  end

  describe "server state" do
    test "data-moja-open follows open, on the plain wrapper" do
      assert attr_of(render_sheet(%{open: false}), "div#filters", "data-moja-open") == "false"
      open = render_sheet(%{open: true})
      assert attr_of(open, "div#filters", "data-moja-open") == "true"
      assert attr_of(open, "div#filters", "data-moja-root") == "attrs"
      assert attr_of(open, "div#filters", "phx-update") == nil
      assert attr_of(open, "ui-drawer", "data-moja-el") == ""
    end

    test "on_open_change becomes a push on the wrapper, with the target" do
      html = render_sheet(%{on_open_change: "open-change", target: "#panel"})

      assert html |> attr_of("div#filters", "data-moja-on-open-change") |> JSON.decode!() ==
               [["push", %{"event" => "open-change", "target" => "#panel"}]]
    end

    test "the root's class is merged onto the wrapper" do
      assert classes(render_sheet(%{}), "div#filters") == ~w(contents me-2)
    end
  end

  describe "the attrs strategy" do
    test "every UI SDK part and the buttons they bind carry the ignore list" do
      html = render_sheet(%{})

      for selector <-
            ~w(ui-drawer ui-drawer-trigger #filters-trigger-button ui-drawer-backdrop
               ui-drawer-viewport ui-drawer-content ui-drawer-title ui-drawer-description
               #filters-close-x #filters-close-x-button) do
        assert [%{"attrs" => @ignored} | _] = ignore_ops(html, selector), selector
      end

      assert ignore_ops(html, "#filters-close") == [
               %{"attrs" => @ignored},
               %{"attrs" => @ignored, "to" => %{"inner" => ":scope > button, :scope > a"}}
             ]
    end

    test "content and backdrop are hidden until UI SDK upgrades them" do
      html = render_sheet(%{open: true})
      assert attr_of(html, "ui-drawer-content", "hidden") == ""
      assert attr_of(html, "ui-drawer-backdrop", "hidden") == ""
    end
  end

  describe "classes" do
    test "content: square, a border on the inner edge only, w-3/4 up to sm:max-w-sm" do
      content = classes(render_sheet(%{}), "ui-drawer-content")

      for c <-
            ~w(flex flex-col gap-4 bg-background shadow-lg
               data-[side=right]:w-3/4 data-[side=right]:border-l data-[side=right]:h-full
               data-[side=left]:w-3/4 data-[side=left]:border-r
               data-[side=top]:border-b data-[side=bottom]:border-t) do
        assert c in content, "missing #{c}"
      end

      # cn/1: the caller's sm:max-w-md replaces sm:max-w-sm for both sides
      assert "sm:max-w-md" in content
      refute Enum.any?(content, &String.starts_with?(&1, "rounded"))
      refute "border" in content
      refute "outline-none" in content
    end

    test "the default side widths" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.sheet_content for="x">
          <.sheet_title for="x">T</.sheet_title>
        </.sheet_content>
        """)

      assert "data-[side=right]:sm:max-w-sm" in classes(html, "ui-drawer-content")
      assert "data-[side=left]:sm:max-w-sm" in classes(html, "ui-drawer-content")
    end

    test "overlay, close button, header, footer, title and description" do
      html = render_sheet(%{})

      assert ~w(fixed inset-0 z-50 bg-black/50) -- classes(html, "ui-drawer-backdrop") == []

      close = classes(html, "#filters-close-x-button")
      assert ~w(absolute top-4 end-4 rounded-xs opacity-70) -- close == []
      refute Enum.any?(close, &String.contains?(&1, "ring"))
      assert attr_of(html, "#filters-close-x-button svg", "aria-hidden") == "true"

      assert ~w(flex flex-col gap-1.5 p-4) --
               classes(html, "#filters-content > div:first-child") == []

      assert html =~ ~s(class="mt-auto flex flex-col gap-2 p-4")
      assert ~w(font-semibold text-foreground) -- classes(html, "ui-drawer-title") == []
      assert ~w(text-sm text-muted-foreground) -- classes(html, "ui-drawer-description") == []
    end

    test "the trigger is a button with the button's variant classes" do
      trigger = classes(render_sheet(%{}), "#filters-trigger-button")
      assert "h-9" in trigger
      assert "rounded-md" in trigger
      assert "border" in trigger
    end

    test "an icon-only trigger needs a label; show_close={false} drops the corner button" do
      assigns = %{}

      assert_raise ArgumentError, ~r/label/, fn ->
        rendered_to_string(~H"""
        <.sheet_trigger for="x" size="icon">+</.sheet_trigger>
        """)
      end

      html =
        rendered_to_string(~H"""
        <.sheet_content for="x" show_close={false}>
          <.sheet_title for="x">T</.sheet_title>
        </.sheet_content>
        """)

      assert attr_of(html, "#x-close-x", "id") == nil
    end
  end

  describe "text" do
    test "the close button and the pending announcement in English" do
      with_locale("en", fn ->
        html = render_sheet(%{})
        assert html =~ ~s(<span class="sr-only">Close</span>)
        assert attr_of(html, "ui-drawer", "pending-announcement") == "Loading"
      end)
    end

    test "the close button and the pending announcement in Kiswahili" do
      with_locale("sw", fn ->
        html = render_sheet(%{})
        assert html =~ ~s(<span class="sr-only">Funga</span>)
        assert attr_of(html, "ui-drawer", "pending-announcement") == "Inapakia"
      end)
    end

    test "the sides example in both languages" do
      for {locale, text} <- [{"en", "From the start edge"}, {"sw", "Kutoka ukingo wa mwanzo"}] do
        with_locale(locale, fn ->
          assert render_component(MojaUI.Examples.Sheet.Sides, id: "example") =~ text
        end)
      end
    end
  end

  describe "the form example (a live component)" do
    test "validates as the person types and closes on a valid submit" do
      {:ok, view, _html} = live(build_conn(), "/examples/sheet/form?locale=en")

      html =
        view
        |> element("#sheet-form-form")
        |> render_change(%{"profile" => %{"name" => "a", "email" => ""}})

      assert html =~ "Name must be at least 2 characters."
      assert attr_of(html, "#sheet-form-name", "aria-invalid") == "true"

      html =
        view
        |> element("#sheet-form-form")
        |> render_submit(%{"profile" => %{"name" => "Neema", "email" => "neema@example.com"}})

      assert html =~ "Invited Neema."
      assert attr_of(html, "div#sheet-form", "data-moja-open") == "false"
    end

    test "a person's open or close reaches the server" do
      {:ok, view, _html} = live(build_conn(), "/examples/sheet/form?locale=en")
      target = with_target(view, "#example")

      html = render_hook(target, "open-change", %{"id" => "sheet-form", "open" => true})
      assert attr_of(html, "div#sheet-form", "data-moja-open") == "true"

      html = render_hook(target, "open-change", %{"id" => "sheet-form", "open" => false})
      assert attr_of(html, "div#sheet-form", "data-moja-open") == "false"
      assert html =~ "The server sees the sheet closed."
    end
  end
end
