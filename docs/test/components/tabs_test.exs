defmodule MojaUIDocs.Components.TabsTest do
  use MojaUIDocs.ComponentCase, async: true

  import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

  @endpoint MojaUIDocsWeb.Endpoint

  import MojaUI.Components.Tabs

  @ignored ~w(role aria-* data-* tabindex popover open inert hidden style)

  defp render_tabs(assigns) do
    assigns =
      Map.merge(
        %{value: "account", on_change: nil, target: nil, orientation: "horizontal"},
        assigns
      )

    rendered_to_string(~H"""
    <.tabs
      id="settings"
      value={@value}
      on_change={@on_change}
      target={@target}
      orientation={@orientation}
      class="w-96"
    >
      <.tabs_list for="settings" label="Settings">
        <.tabs_trigger for="settings" value="account">Account</.tabs_trigger>
        <.tabs_trigger for="settings" value={:password} disabled>Password</.tabs_trigger>
      </.tabs_list>
      <.tabs_content for="settings" value="account">Account panel</.tabs_content>
      <.tabs_content for="settings" value={:password} class="p-4">Password panel</.tabs_content>
    </.tabs>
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
    test "every part derives its id from the root id and the value" do
      html = render_tabs(%{})

      for id <-
            ~w(settings settings-tabs settings-list settings-trigger-account
               settings-trigger-account-button settings-trigger-password
               settings-trigger-password-button settings-content-account
               settings-content-password) do
        assert attr_of(html, "##{id}", "id") == id, "no element with id #{id}"
      end

      assert attr_of(html, "ui-tabs", "id") == "settings-tabs"
      assert attr_of(html, "ui-tabs-list", "id") == "settings-list"
      assert attr_of(html, "ui-tabs-tab > button", "id") == "settings-trigger-account-button"
      assert attr_of(html, "ui-tabs-panel", "id") == "settings-content-account"
    end

    test "a value that is not id-safe is made safe in the ids only" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.tabs_trigger for="t" value="two words">Two</.tabs_trigger>
        <.tabs_content for="t" value="two words">Two</.tabs_content>
        """)

      assert attr_of(html, "ui-tabs-tab", "id") == "t-trigger-two-words"
      assert attr_of(html, "ui-tabs-tab", "value") == "two words"
      assert attr_of(html, "ui-tabs-panel", "id") == "t-content-two-words"
      assert attr_of(html, "ui-tabs-panel", "value") == "two words"
    end
  end

  describe "server state" do
    test "data-moja-value follows value, on the plain attrs wrapper" do
      html = render_tabs(%{value: "account"})
      assert attr_of(html, "div#settings", "data-moja-value") == "account"
      assert attr_of(html, "div#settings", "data-moja-root") == "attrs"
      assert attr_of(html, "div#settings", "data-moja-id") == "settings"
      # The wrapper is not ignored: the server keeps patching the panels.
      assert attr_of(html, "div#settings", "phx-update") == nil
      assert "contents" in classes(html, "div#settings")
      # The first selection comes from the same value.
      assert attr_of(html, "ui-tabs", "default-value") == "account"

      html = render_tabs(%{value: :password})
      assert attr_of(html, "div#settings", "data-moja-value") == "password"
      assert attr_of(html, "ui-tabs", "default-value") == "password"
    end

    test "with no value the first enabled tab is UI SDK's choice" do
      html = render_tabs(%{value: nil})
      assert attr_of(html, "div#settings", "data-moja-value") == ""
      assert attr_of(html, "ui-tabs", "default-value") == nil
    end

    test "on_change becomes a push on the wrapper, with the target" do
      html = render_tabs(%{on_change: "tab", target: "#panel"})
      [["push", push]] = JSON.decode!(attr_of(html, "div#settings", "data-moja-on-change"))
      assert push["event"] == "tab"
      assert push["target"] == "#panel"
    end

    test "orientation and activation reach UI SDK and the layout" do
      html = render_tabs(%{orientation: "vertical"})
      assert attr_of(html, "ui-tabs", "orientation") == "vertical"
      assert attr_of(html, "ui-tabs", "data-orientation") == "vertical"
      assert attr_of(html, "ui-tabs", "activation") == "automatic"

      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.tabs id="m" activation="manual">
          <.tabs_list for="m">
            <.tabs_trigger for="m" value="a">A</.tabs_trigger>
          </.tabs_list>
        </.tabs>
        """)

      assert attr_of(html, "ui-tabs", "activation") == "manual"
    end

    test "an unknown orientation raises" do
      assigns = %{}

      assert_raise ArgumentError, ~r/orientation/, fn ->
        rendered_to_string(~H"""
        <.tabs id="x" orientation="diagonal"><span /></.tabs>
        """)
      end
    end
  end

  describe "parts" do
    test "every UI SDK part and each tab button carry the ignore list" do
      html = render_tabs(%{})

      for selector <-
            ~w(ui-tabs ui-tabs-list ui-tabs-tab #settings-trigger-account-button ui-tabs-panel) do
        assert [%{"attrs" => @ignored}] = ignore_ops(html, selector), selector
      end
    end

    test "panels stay mounted and all but the selected one start hidden" do
      html = render_tabs(%{})
      assert attr_of(html, "#settings-content-account", "hidden") == nil
      assert attr_of(html, "#settings-content-account", "keep-mounted") == ""
      assert attr_of(html, "#settings-content-password", "hidden") == ""
    end

    test "without a value the first panel is the one shown" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.tabs id="t">
          <.tabs_list for="t">
            <.tabs_trigger for="t" value="a">A</.tabs_trigger>
            <.tabs_trigger for="t" value="b">B</.tabs_trigger>
          </.tabs_list>
          <.tabs_content for="t" value="a">a</.tabs_content>
          <.tabs_content for="t" value="b">b</.tabs_content>
        </.tabs>
        """)

      assert attr_of(html, "#t-content-a", "hidden") == nil
      assert attr_of(html, "#t-content-b", "hidden") == ""
    end

    test "a disabled tab is marked on its part, not on its button" do
      html = render_tabs(%{})
      assert attr_of(html, "#settings-trigger-password", "disabled") == ""
      assert attr_of(html, "#settings-trigger-account", "disabled") == nil
      # APG: a disabled tab stays focusable, so its button is not disabled.
      assert attr_of(html, "#settings-trigger-password-button", "disabled") == nil
      assert attr_of(html, "#settings-trigger-password-button", "type") == "button"
    end

    test "the list: shadcn's muted track, its name and variant" do
      html = render_tabs(%{})
      list = classes(html, "ui-tabs-list")

      for c <-
            ~w(bg-muted rounded-lg p-[3px] inline-flex w-fit text-muted-foreground
               group-data-[orientation=horizontal]/tabs:h-9) do
        assert c in list, "list lacks #{c}"
      end

      assert attr_of(html, "ui-tabs-list", "aria-label") == "Settings"
      assert attr_of(html, "ui-tabs-list", "data-variant") == "default"
    end

    test "the line variant drops the track" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.tabs_list for="t" variant="line"><span /></.tabs_list>
        """)

      list = classes(html, "ui-tabs-list")
      assert "bg-transparent" in list
      refute "bg-muted" in list
      assert attr_of(html, "ui-tabs-list", "data-variant") == "line"
    end

    test "the trigger: shadcn's shape, UI SDK's state attributes, D7 focus" do
      html = render_tabs(%{})
      trigger = classes(html, "#settings-trigger-account-button")

      for c <-
            ~w|rounded-md h-[calc(100%-1px)] px-2 py-1 text-sm font-medium
               data-selected:bg-background data-selected:text-foreground
               group-data-[variant=default]/tabs-list:data-selected:shadow-sm
               dark:data-selected:bg-input/30 dark:data-selected:border-input
               data-disabled:opacity-50 group-data-[orientation=vertical]/tabs:after:-end-1| do
        assert c in trigger, "trigger lacks #{c}"
      end

      refute Enum.any?(trigger, &String.contains?(&1, "ring-ring/50"))
      refute Enum.any?(trigger, &String.contains?(&1, "outline-none"))
      refute Enum.any?(trigger, &String.contains?(&1, "-right-"))
    end

    test "the caller's class wins on the root, the trigger and the panel" do
      html = render_tabs(%{})
      assert "w-96" in classes(html, "ui-tabs")
      assert "flex" in classes(html, "ui-tabs")
      assert "data-[orientation=horizontal]:flex-col" in classes(html, "ui-tabs")
      assert "p-4" in classes(html, "#settings-content-password")
      assert "flex-1" in classes(html, "#settings-content-password")
      refute "outline-none" in classes(html, "#settings-content-password")
    end
  end

  describe "nav_tabs" do
    defp render_nav(value) do
      assigns = %{value: value}

      rendered_to_string(~H"""
      <.nav_tabs label="Settings" value={@value}>
        <:item value="profile" patch="/settings/profile">Profile</:item>
        <:item value={:billing} navigate="/settings/billing">Billing</:item>
        <:item value="docs" href="/docs" class="me-2">Docs</:item>
      </.nav_tabs>
      """)
    end

    test "a nav of links, not a tab list" do
      html = render_nav("profile")
      assert attr_of(html, "nav", "aria-label") == "Settings"
      refute html =~ ~s(role="tab)
      refute html =~ "<ui-"
      assert attr_of(html, ~s(a[href="/settings/profile"]), "data-phx-link") == "patch"
      assert attr_of(html, ~s(a[href="/settings/billing"]), "data-phx-link") == "redirect"
      assert attr_of(html, ~s(a[href="/docs"]), "data-phx-link") == nil
    end

    test "the current link has aria-current=page and the selected style" do
      html = render_nav(:billing)
      assert attr_of(html, ~s(a[href="/settings/billing"]), "aria-current") == "page"
      assert attr_of(html, ~s(a[href="/settings/billing"]), "data-selected") == ""
      assert attr_of(html, ~s(a[href="/settings/profile"]), "aria-current") == nil
      assert attr_of(html, ~s(a[href="/settings/profile"]), "data-selected") == nil
      assert "data-selected:bg-background" in classes(html, ~s(a[href="/settings/billing"]))
      assert "me-2" in classes(html, ~s(a[href="/docs"]))
      assert "bg-muted" in classes(html, "nav > div")
      assert attr_of(html, "nav", "data-orientation") == "horizontal"
    end

    test "no value: no current link" do
      html = render_nav(nil)
      refute html =~ "aria-current"
    end
  end

  describe "text in the examples" do
    test "the basic example in English" do
      with_locale("en", fn ->
        html = render_component(MojaUI.Examples.Tabs.Basic, id: "example")
        assert html =~ "Save changes"
        assert attr_of(html, "ui-tabs-list", "aria-label") == "Account settings"
      end)
    end

    test "the basic example in Kiswahili" do
      with_locale("sw", fn ->
        html = render_component(MojaUI.Examples.Tabs.Basic, id: "example")
        assert html =~ "Hifadhi mabadiliko"
        assert attr_of(html, "ui-tabs-list", "aria-label") == "Mipangilio ya akaunti"
      end)
    end
  end

  describe "the examples (live components)" do
    test "a person's choice reaches the server, which owns the value" do
      {:ok, view, html} = live(build_conn(), "/examples/tabs/server_value?locale=en")
      assert attr_of(html, "div#tabs-server", "data-moja-value") == "overview"

      html = view |> element("#tabs-server-set-reports") |> render_click()
      assert attr_of(html, "div#tabs-server", "data-moja-value") == "reports"

      html =
        render_hook(with_target(view, "#example"), "changed", %{
          "id" => "tabs-server",
          "value" => "analytics"
        })

      assert attr_of(html, "div#tabs-server", "data-moja-value") == "analytics"
      assert attr_of(html, "#tabs-server-value", "id") == "tabs-server-value"
      assert html =~ ~r/id="tabs-server-changes"[^>]*>1</
    end

    test "the live panel validates while the person types" do
      {:ok, view, _html} = live(build_conn(), "/examples/tabs/live_panel?locale=en")

      html = view |> element("#tabs-live-form") |> render_change(%{"note" => %{"note" => "ab"}})
      assert html =~ "A note needs at least 3 characters."

      html = view |> element("#tabs-live-form") |> render_change(%{"note" => %{"note" => "abc"}})
      refute html =~ "A note needs at least 3 characters."
    end

    test "the nav example follows the URL" do
      {:ok, view, html} = live(build_conn(), "/examples/tabs/nav?locale=en")
      assert attr_of(html, ~s(a[href="?section=profile"]), "aria-current") == "page"

      view |> element(~s(a[href="?section=team"])) |> render_click()
      html = render(view)
      assert attr_of(html, ~s(a[href="?section=team"]), "aria-current") == "page"
      assert attr_of(html, ~s(a[href="?section=profile"]), "aria-current") == nil
      assert html =~ "Section: team"
    end
  end
end
