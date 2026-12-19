defmodule MojaUIDocs.Components.SidebarTest do
  use MojaUIDocs.ComponentCase, async: true

  import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

  @endpoint MojaUIDocsWeb.Endpoint

  import MojaUI.Components.Sidebar

  doctest MojaUI.Components.Sidebar, import: true

  defp render_sidebar(assigns) do
    assigns =
      Map.merge(
        %{
          open: true,
          collapsible: "icon",
          side: "start",
          on_open_change: nil,
          variant: "sidebar"
        },
        assigns
      )

    rendered_to_string(~H"""
    <.sidebar_provider class="h-full">
      <.sidebar
        :let={sb}
        id="nav"
        open={@open}
        side={@side}
        variant={@variant}
        collapsible={@collapsible}
        on_open_change={@on_open_change}
        class="absolute"
      >
        <.sidebar_header>
          <p>Header</p>
        </.sidebar_header>
        <.sidebar_content>
          <.sidebar_group>
            <.sidebar_group_label>Platform</.sidebar_group_label>
            <.sidebar_menu>
              <.sidebar_menu_item>
                <.sidebar_menu_button patch="?page=calls" current>
                  <span>Calls</span>
                </.sidebar_menu_button>
                <.sidebar_menu_badge>3</.sidebar_menu_badge>
              </.sidebar_menu_item>
              <.sidebar_menu_item>
                <.sidebar_menu_button id={"tasks" <> sb.suffix} tooltip="Tasks">
                  <span>Tasks</span>
                </.sidebar_menu_button>
              </.sidebar_menu_item>
            </.sidebar_menu>
          </.sidebar_group>
        </.sidebar_content>
        <.sidebar_footer>
          <p data-copy={to_string(sb.mobile)}>Footer</p>
        </.sidebar_footer>
        <.sidebar_rail />
      </.sidebar>
      <.sidebar_inset>
        <.sidebar_trigger for="nav" />
      </.sidebar_inset>
    </.sidebar_provider>
    """)
  end

  describe "the sidebar" do
    test "expanded: data-state, no collapsible mode, the hook and the server's value" do
      html = render_sidebar(%{})

      assert attr_of(html, "#nav", "data-state") == "expanded"
      assert attr_of(html, "#nav", "data-collapsible") == ""
      assert attr_of(html, "#nav", "data-collapsible-mode") == "icon"
      assert attr_of(html, "#nav", "data-open") == "true"
      assert attr_of(html, "#nav", "data-side") == "start"
      assert attr_of(html, "#nav", "data-cookie") == "sidebar_state"
      assert attr_of(html, "#nav", "data-shortcut") == "b"
      assert attr_of(html, "#nav", "phx-hook") =~ ~r/\.Sidebar$/
      assert classes(html, "#nav") == ~w(group peer hidden text-sidebar-foreground md:block)
    end

    test "collapsed by the server: data-collapsible is the mode" do
      html = render_sidebar(%{open: false})

      assert attr_of(html, "#nav", "data-state") == "collapsed"
      assert attr_of(html, "#nav", "data-collapsible") == "icon"
      assert attr_of(html, "#nav", "data-open") == "false"
    end

    test "a patch leaves the browser's state alone" do
      ops = html_ignore_ops(render_sidebar(%{}), "#nav")
      assert %{"attrs" => attrs} = hd(ops)
      assert Enum.sort(attrs) == ~w(data-collapsible data-instant data-state)
    end

    test "the container is shadcn's, logical, and the caller's class wins" do
      html = render_sidebar(%{})
      c = classes(html, "#nav-container")

      assert "absolute" in c
      refute "fixed" in c
      assert "start-0" in c
      assert "group-data-[collapsible=offcanvas]:start-[calc(var(--sidebar-width)*-1)]" in c
      assert "group-data-[side=start]:border-e" in c
      assert "group-data-[collapsible=icon]:w-(--sidebar-width-icon)" in c

      end_html = render_sidebar(%{side: "end", variant: "floating"})
      c = classes(end_html, "#nav-container")
      assert "end-0" in c
      assert "p-2" in c
    end

    test "on_open_change is an event name or a %JS{}" do
      html = render_sidebar(%{on_open_change: "sidebar"})

      assert [["push", %{"event" => "sidebar"}]] =
               JSON.decode!(attr_of(html, "#nav", "data-on-open-change"))

      assert_raise ArgumentError, ~r/on_open_change/, fn ->
        render_sidebar(%{on_open_change: 42})
      end
    end

    test "the provider sets the width variables, and style can change them" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.sidebar_provider id="p" style="--sidebar-width: 20rem;">
          <p>x</p>
        </.sidebar_provider>
        """)

      assert attr_of(html, "#p", "style") ==
               "--sidebar-width: 16rem; --sidebar-width-icon: 3rem; --sidebar-width: 20rem;"

      assert "group/sidebar-wrapper" in classes(html, "#p")
    end

    test "collapsible none: a plain column, no hook and no sheet" do
      html = render_sidebar(%{collapsible: "none"})

      assert attr_of(html, "#nav", "phx-hook") == nil
      assert attr_of(html, "#nav-mobile", "id") == nil
      assert "w-(--sidebar-width)" in classes(html, "#nav")
    end
  end

  describe "the phone sheet" do
    test "the content is rendered twice: beside the page and in the sheet" do
      html = render_sidebar(%{})

      assert attr_of(html, "#nav-mobile", "data-moja-id") == "nav-mobile"
      assert attr_of(html, "#nav-mobile-content", "data-mobile") == "true"
      assert attr_of(html, "#nav-mobile-content", "data-slot") == "sidebar"
      assert html =~ ~s(data-copy="false")
      assert html =~ ~s(data-copy="true")
      # the slot's suffix keeps ids apart
      assert attr_of(html, "#tasks", "id") == "tasks"
      assert attr_of(html, "#tasks-mobile", "id") == "tasks-mobile"
      # no close button: Escape and the overlay close it, as in shadcn
      assert attr_of(html, "#nav-mobile-close-x", "id") == nil
    end

    test "the sheet's hidden title in English" do
      with_locale("en", fn ->
        html = render_sidebar(%{})
        assert text_of(html, "#nav-mobile-title") == "Sidebar"
        assert text_of(html, "#nav-mobile-description") == "Displays the mobile sidebar."
      end)
    end

    test "the sheet's hidden title in Kiswahili" do
      with_locale("sw", fn ->
        html = render_sidebar(%{})
        assert text_of(html, "#nav-mobile-title") == "Menyu ya pembeni"
      end)
    end
  end

  describe "trigger and rail" do
    test "the trigger toggles the sidebar by id, with a translated name" do
      with_locale("en", fn ->
        html = render_sidebar(%{})

        assert attr_of(html, "[data-sidebar=trigger]", "aria-label") == "Toggle Sidebar"
        assert attr_of(html, "[data-sidebar=trigger]", "aria-controls") == "nav"

        assert [["dispatch", %{"event" => "moja:toggle", "to" => "#nav"}]] =
                 JSON.decode!(attr_of(html, "[data-sidebar=trigger]", "phx-click"))

        assert "size-7" in classes(html, "[data-sidebar=trigger]")
      end)
    end

    test "the trigger's name in Kiswahili" do
      with_locale("sw", fn ->
        html = render_sidebar(%{})

        assert attr_of(html, "[data-sidebar=trigger]", "aria-label") ==
                 "Fungua au funga menyu ya pembeni"
      end)
    end

    test "the rail takes no focus and toggles the closest sidebar" do
      html = render_sidebar(%{})

      assert attr_of(html, "#nav [data-sidebar=rail]", "tabindex") == "-1"
      assert attr_of(html, "#nav [data-sidebar=rail]", "title") == "Toggle Sidebar"

      assert [
               [
                 "dispatch",
                 %{"event" => "moja:toggle", "to" => %{"closest" => "[data-slot=sidebar]"}}
               ]
             ] =
               JSON.decode!(attr_of(html, "#nav [data-sidebar=rail]", "phx-click"))
    end
  end

  describe "menu" do
    test "a current link: data-active, aria-current and shadcn's classes" do
      html = render_sidebar(%{})
      sel = "#nav [data-sidebar=menu-button][data-active=true]"

      assert attr_of(html, sel, "aria-current") == "page"
      assert attr_of(html, sel, "href") == "?page=calls"
      assert attr_of(html, sel, "data-size") == "default"
      c = classes(html, sel)
      assert "h-8" in c
      assert "text-start" in c
      assert "data-[active=true]:bg-sidebar-accent" in c
      assert "group-data-[collapsible=icon]:size-8!" in c
      refute "outline-hidden" in c
      refute "focus-visible:ring-2" in c
    end

    test "a button with a tooltip needs an id" do
      html = render_sidebar(%{})

      assert attr_of(html, "#tasks", "type") == "button"
      assert attr_of(html, "#tasks", "data-active") == "false"
      assert attr_of(html, "#tasks", "aria-current") == nil

      assert attr_of(html, "ui-tooltip#tasks-tooltip", "type") == "description"
      # the trigger wraps the button outside the tooltip and names it with `for`
      assert attr_of(html, "ui-tooltip-trigger:has(> #tasks)", "for") == "tasks-tooltip"
      assert attr_of(html, "ui-tooltip#tasks-tooltip #tasks", "id") == nil

      assigns = %{}

      assert_raise ArgumentError, ~r/tooltip.*needs an `id`/, fn ->
        rendered_to_string(~H"""
        <.sidebar_menu_button tooltip="Tasks"><span>Tasks</span></.sidebar_menu_button>
        """)
      end
    end

    test "lg drops the padding on the rail; default keeps p-2" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.sidebar_menu_button id="a" size="lg"><span>A</span></.sidebar_menu_button>
        <.sidebar_menu_button id="b"><span>B</span></.sidebar_menu_button>
        """)

      assert "group-data-[collapsible=icon]:p-0!" in classes(html, "#a")
      refute "group-data-[collapsible=icon]:p-2!" in classes(html, "#a")
      assert "group-data-[collapsible=icon]:p-2!" in classes(html, "#b")
    end

    test "badge, label, actions and the sub-menu" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <div id="w">
          <.sidebar_group_label id="l">Platform</.sidebar_group_label>
          <.sidebar_group_action id="ga" label="Add project"><span>+</span></.sidebar_group_action>
          <.sidebar_menu_action id="ma" label="More" show_on_hover><span>…</span></.sidebar_menu_action>
          <.sidebar_menu_badge id="b">3</.sidebar_menu_badge>
          <.sidebar_menu_sub id="s">
            <.sidebar_menu_sub_item>
              <.sidebar_menu_sub_button id="sb" href="/x" current>History</.sidebar_menu_sub_button>
            </.sidebar_menu_sub_item>
          </.sidebar_menu_sub>
          <.sidebar_menu_skeleton id="sk" show_icon />
        </div>
        """)

      assert "group-data-[collapsible=icon]:opacity-0" in classes(html, "#l")
      assert attr_of(html, "#ga", "aria-label") == "Add project"
      assert "end-3" in classes(html, "#ga")
      assert attr_of(html, "#ma", "aria-label") == "More"
      assert "md:opacity-0" in classes(html, "#ma")
      assert "end-1" in classes(html, "#b")
      assert "group-data-[collapsible=icon]:hidden" in classes(html, "#b")
      assert "border-s" in classes(html, "#s")
      assert attr_of(html, "#sb", "aria-current") == "page"

      assert attr_of(html, "#sk [data-sidebar=menu-skeleton-text]", "style") =~
               "--skeleton-width: 70%"
    end
  end

  describe "the saved state" do
    test "sidebar_open?/1 reads the cookie or session value" do
      assert sidebar_open?(%{"sidebar_state" => "false"}) == false
      assert sidebar_open?(%{"sidebar_state" => "true"}) == true
      assert sidebar_open?(%{"sidebar_state" => "junk"}) == true
      assert sidebar_open?(%{}, "sidebar_state", false) == false
      assert sidebar_open?(%{"other" => "false"}, "other") == false
      assert sidebar_open?(nil) == true
    end
  end

  describe "the example" do
    test "renders in English and Kiswahili" do
      en = build_conn() |> get("/examples/sidebar/app?locale=en") |> html_response(200)
      assert en =~ "Usage and billing"
      assert en =~ ~s(aria-current="page")

      sw = build_conn() |> get("/examples/sidebar/app?locale=sw") |> html_response(200)
      assert sw =~ "Matumizi na malipo"
    end
  end

  defp html_ignore_ops(html, selector) do
    html
    |> attr_of(selector, "phx-mounted")
    |> JSON.decode!()
    |> Enum.filter(fn [op, _] -> op == "ignore_attrs" end)
    |> Enum.map(fn [_, args] -> args end)
  end

  defp text_of(html, selector) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query(selector)
    |> LazyHTML.text()
    |> String.trim()
  end

  defp html_response(conn, status), do: Phoenix.ConnTest.html_response(conn, status)
end
