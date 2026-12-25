defmodule MojaUIDocs.Components.DrawerTest do
  use MojaUIDocs.ComponentCase, async: true

  import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

  @endpoint MojaUIDocsWeb.Endpoint

  import MojaUI.Components.Drawer

  @ignored ~w(role aria-* data-* tabindex popover open inert hidden style)

  defp render_drawer(assigns) do
    assigns = Map.merge(%{open: false, on_open_change: nil, target: nil}, assigns)

    rendered_to_string(~H"""
    <.drawer id="goal" open={@open} on_open_change={@on_open_change} target={@target}>
      <.drawer_trigger for="goal" variant="outline">Set a goal</.drawer_trigger>
      <.drawer_content for="goal" class="max-h-[60vh]">
        <.drawer_header>
          <.drawer_title for="goal">Move goal</.drawer_title>
          <.drawer_description for="goal">Set your daily goal.</.drawer_description>
        </.drawer_header>
        <.drawer_footer>
          <.drawer_close for="goal"><button type="button">Cancel</button></.drawer_close>
        </.drawer_footer>
      </.drawer_content>
    </.drawer>
    """)
  end

  defp ignore_ops(html, selector) do
    html
    |> attr_of(selector, "phx-mounted")
    |> JSON.decode!()
    |> Enum.filter(fn [op, _] -> op == "ignore_attrs" end)
    |> Enum.map(fn [_, args] -> args end)
  end

  describe "ids" do
    test "every part derives its id from the root id" do
      html = render_drawer(%{})

      for id <-
            ~w(goal goal-drawer goal-trigger goal-trigger-button goal-backdrop goal-viewport
               goal-content goal-handle goal-title goal-description goal-close) do
        assert attr_of(html, "##{id}", "id") == id, "no element with id #{id}"
      end

      assert attr_of(html, "ui-drawer", "side") == "bottom"
      assert attr_of(html, "ui-drawer-viewport > ui-drawer-content", "id") == "goal-content"
    end

    test "no close button in the corner unless asked for" do
      assert attr_of(render_drawer(%{}), "#goal-close-x", "id") == nil
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.drawer_content for="x" show_close>
          <.drawer_title for="x">T</.drawer_title>
        </.drawer_content>
        """)

      assert attr_of(html, "#x-close-x-button", "type") == "button"
    end
  end

  describe "server state" do
    test "data-moja-open follows open, on the plain wrapper" do
      assert attr_of(render_drawer(%{open: false}), "div#goal", "data-moja-open") == "false"
      open = render_drawer(%{open: true})
      assert attr_of(open, "div#goal", "data-moja-open") == "true"
      assert attr_of(open, "div#goal", "data-moja-root") == "attrs"
      assert attr_of(open, "div#goal", "phx-update") == nil
    end

    test "on_open_change becomes a push on the wrapper, with the target" do
      html = render_drawer(%{on_open_change: "open-change", target: "#panel"})

      assert html |> attr_of("div#goal", "data-moja-on-open-change") |> JSON.decode!() ==
               [["push", %{"event" => "open-change", "target" => "#panel"}]]
    end
  end

  describe "the attrs strategy" do
    test "every UI SDK part carries the ignore list" do
      html = render_drawer(%{})

      for selector <-
            ~w(ui-drawer ui-drawer-trigger #goal-trigger-button ui-drawer-backdrop
               ui-drawer-viewport ui-drawer-content ui-drawer-title ui-drawer-description) do
        assert [%{"attrs" => @ignored} | _] = ignore_ops(html, selector), selector
      end

      assert ignore_ops(html, "#goal-close") == [
               %{"attrs" => @ignored},
               %{"attrs" => @ignored, "to" => %{"inner" => ":scope > button, :scope > a"}}
             ]
    end
  end

  describe "classes" do
    test "content: the bottom sheet, rounded at the top, the caller's class wins" do
      content = classes(render_drawer(%{}), "ui-drawer-content")

      for c <-
            ~w(group/drawer-content flex h-auto w-full flex-col bg-background mt-24
               rounded-t-lg border-t max-h-[60vh]) do
        assert c in content, "missing #{c}"
      end

      refute "max-h-[80vh]" in content
      refute "outline-none" in content
    end

    test "the handle bar is decorative" do
      html = render_drawer(%{})
      assert attr_of(html, "#goal-handle", "aria-hidden") == "true"

      assert ~w(mx-auto mt-4 h-2 w-[100px] shrink-0 rounded-full bg-muted) --
               classes(html, "#goal-handle") == []
    end

    test "overlay, header, footer, title and description" do
      html = render_drawer(%{})

      assert ~w(fixed inset-0 z-50 bg-black/50) -- classes(html, "ui-drawer-backdrop") == []

      assert ~w(flex flex-col gap-0.5 p-4 text-center md:gap-1.5 md:text-start) --
               classes(html, "#goal-content > div:nth-child(2)") == []

      assert html =~ ~s(class="mt-auto flex flex-col gap-2 p-4 )
      assert ~w(font-semibold text-foreground) -- classes(html, "ui-drawer-title") == []
      assert ~w(text-sm text-muted-foreground) -- classes(html, "ui-drawer-description") == []
    end

    test "an icon-only trigger needs a label" do
      assigns = %{}

      assert_raise ArgumentError, ~r/label/, fn ->
        rendered_to_string(~H"""
        <.drawer_trigger for="x" size="icon">+</.drawer_trigger>
        """)
      end
    end
  end

  describe "sides, sizes, resting heights, dialog" do
    defp content_classes(assigns) do
      ~H"""
      <.drawer_content for="x" size={@size}>
        <.drawer_title for="x">T</.drawer_title>
      </.drawer_content>
      """
      |> rendered_to_string()
      |> classes("ui-drawer-content")
    end

    test "side, resting heights and dismissible reach the element" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.drawer
          id="x"
          side="end"
          snap_points={[0.4, "20rem", 1]}
          snap_point={0.4}
          on_snap_change="height"
          dismissible={false}
        >
          x
        </.drawer>
        """)

      for {name, value} <- [
            {"side", "end"},
            {"snap-points", "0.4,20rem,1"},
            {"snap-point", "0.4"},
            {"dismissible", "false"},
            {"driver", nil},
            {"data-moja-desktop", nil}
          ],
          do: assert(attr_of(html, "ui-drawer", name) == value, name)

      assert [["push", %{"event" => "height"}]] =
               html |> attr_of("#x", "data-moja-on-change") |> JSON.decode!()

      plain = render_drawer(%{})
      assert attr_of(plain, "ui-drawer", "snap-points") == nil
      assert attr_of(plain, "ui-drawer", "dismissible") == "true"
    end

    test "sizes: height from the bottom, width from a side" do
      assert "max-h-[80vh]" in content_classes(%{size: "default"})
      assert "data-[side=right]:sm:max-w-sm" in content_classes(%{size: "default"})

      full = content_classes(%{size: "full"})
      assert "h-[calc(100dvh-3rem)]" in full
      refute "h-auto" in full
      refute "mt-24" in full
      refute "data-[side=left]:w-3/4" in full
    end

    test "the handle: a bar, a named button in both languages, or none" do
      for {locale, label} <- [{"en", "Change the height"}, {"sw", "Badili urefu"}] do
        with_locale(locale, fn ->
          assigns = %{}

          html =
            rendered_to_string(~H"""
            <.drawer_content for="x" handle="button">x</.drawer_content>
            <.drawer_content for="y" handle="button" handle_label="Pull">x</.drawer_content>
            <.drawer_content for="z" handle="none">x</.drawer_content>
            """)

          assert attr_of(html, "ui-drawer-handle#x-handle > button", "aria-label") == label
          assert attr_of(html, "#y-handle-button", "aria-label") == "Pull"
          assert attr_of(html, "#z-handle", "id") == nil
        end)
      end
    end

    test "a dialog on a wide screen moves by pointer, and takes no side or resting heights" do
      assigns = %{}
      html = rendered_to_string(~H|<.drawer id="x" desktop="dialog">x</.drawer>|)
      assert attr_of(html, "ui-drawer", "data-moja-desktop") == "dialog"
      assert attr_of(html, "ui-drawer", "driver") == "pointer"

      assert_raise ArgumentError, ~r/side/, fn ->
        rendered_to_string(~H|<.drawer id="x" desktop="dialog" side="top">x</.drawer>|)
      end

      assert_raise ArgumentError, ~r/snap_points/, fn ->
        rendered_to_string(~H|<.drawer id="x" desktop="dialog" snap_points={[1]}>x</.drawer>|)
      end
    end

    test "the new examples in both languages" do
      for {locale, example, text} <- [
            {"en", "sides", "Opening hours"},
            {"sw", "sides", "Saa za kufungua"},
            {"en", "snap_points", "Opens at 40% of the screen"},
            {"sw", "snap_points", "Hufunguka kwa asilimia 40 ya skrini"},
            {"en", "nested", "Change the name"},
            {"sw", "nested", "Badili jina"},
            {"en", "responsive", "Edit profile"},
            {"sw", "responsive", "Hariri wasifu"}
          ] do
        {:ok, _view, html} = live(build_conn(), "/examples/drawer/#{example}?locale=#{locale}")
        assert html =~ text
      end
    end
  end

  describe "text" do
    test "the pending announcement and the close label in both languages" do
      assigns = %{}

      for {locale, loading, close} <- [{"en", "Loading", "Close"}, {"sw", "Inapakia", "Funga"}] do
        with_locale(locale, fn ->
          assert attr_of(render_drawer(%{}), "ui-drawer", "pending-announcement") == loading

          html =
            rendered_to_string(~H"""
            <.drawer_content for="x" show_close>
              <.drawer_title for="x">T</.drawer_title>
            </.drawer_content>
            """)

          assert html =~ ~s(<span class="sr-only">#{close}</span>)
        end)
      end
    end

    test "the basic example in both languages" do
      for {locale, text} <- [{"en", "Set your daily activity goal."}, {"sw", "Weka lengo lako"}] do
        with_locale(locale, fn ->
          assert render_component(MojaUI.Examples.Drawer.Basic, id: "example") =~ text
        end)
      end
    end
  end

  describe "live content" do
    test "the basic example's buttons change the goal on the server" do
      {:ok, view, _html} = live(build_conn(), "/examples/drawer/basic?locale=en")
      html = view |> element("#drawer-basic-more") |> render_click()
      assert html |> attr_of("#drawer-basic-goal", "id") == "drawer-basic-goal"
      assert html =~ "360"
    end

    test "the form example validates and closes on a valid submit" do
      {:ok, view, _html} = live(build_conn(), "/examples/drawer/form?locale=en")

      html =
        view
        |> element("#drawer-form-form")
        |> render_change(%{"profile" => %{"name" => "a", "email" => ""}})

      assert html =~ "Name must be at least 2 characters."

      target = with_target(view, "#example")
      render_hook(target, "open-change", %{"id" => "drawer-form", "open" => true})

      html =
        view
        |> element("#drawer-form-form")
        |> render_submit(%{"profile" => %{"name" => "Neema", "email" => ""}})

      assert html =~ "Invited Neema."
      assert attr_of(html, "div#drawer-form", "data-moja-open") == "false"
    end
  end
end
