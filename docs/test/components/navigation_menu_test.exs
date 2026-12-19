defmodule MojaUIDocs.Components.NavigationMenuTest do
  use MojaUIDocs.ComponentCase, async: true

  import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

  @endpoint MojaUIDocsWeb.Endpoint

  import MojaUI.Components.NavigationMenu

  @ignored ~w(role aria-* data-* tabindex popover open inert hidden style)

  defp render_menu(extra \\ %{}) do
    assigns =
      Map.merge(
        %{
          value: nil,
          on_change: nil,
          target: nil,
          viewport: false,
          remount: nil,
          label: nil,
          page: "start"
        },
        extra
      )

    rendered_to_string(~H"""
    <.navigation_menu
      id="site"
      value={@value}
      on_change={@on_change}
      target={@target}
      viewport={@viewport}
      remount={@remount}
      label={@label}
      class="w-full"
    >
      <.navigation_menu_list for="site">
        <.navigation_menu_item for="site" value="guides">
          <.navigation_menu_trigger for="site" value="guides">Guides</.navigation_menu_trigger>
          <.navigation_menu_content for="site" value="guides">
            <ul>
              <li>
                <.navigation_menu_link for="site" patch="/docs/start" current={@page == "start"}>
                  Getting started
                </.navigation_menu_link>
              </li>
              <li>
                <.navigation_menu_link
                  for="site"
                  navigate="/docs/theming"
                  current={@page == "theming"}
                >
                  Theming
                </.navigation_menu_link>
              </li>
            </ul>
          </.navigation_menu_content>
        </.navigation_menu_item>
        <.navigation_menu_item for="site" value={:reference}>
          <.navigation_menu_trigger for="site" value={:reference} disabled>
            Reference
          </.navigation_menu_trigger>
          <.navigation_menu_content for="site" value={:reference} side_offset={10} class="w-96">
            Reference panel
          </.navigation_menu_content>
        </.navigation_menu_item>
        <.navigation_menu_item for="site" value="docs">
          <.navigation_menu_link
            for="site"
            href="/docs"
            class={navigation_menu_trigger_style()}
            close_on_select
          >
            Docs
          </.navigation_menu_link>
        </.navigation_menu_item>
      </.navigation_menu_list>
      <.navigation_menu_indicator for="site" />
    </.navigation_menu>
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
      html = render_menu()

      for id <-
            ~w(site site-nav site-list site-item-guides site-trigger-guides
               site-trigger-guides-button site-content-guides site-item-reference
               site-trigger-reference-button site-content-reference
               site-item-docs site-link-docs site-link-docs-link site-indicator) do
        assert attr_of(html, "##{id}", "id") == id, "no element with id #{id}"
      end

      assert attr_of(html, "ui-navigation-menu", "id") == "site-nav"
      assert attr_of(html, "ui-navigation-menu-item", "value") == "guides"
      assert attr_of(html, "#site-item-reference", "value") == "reference"
      assert attr_of(html, "#site-trigger-guides > button", "id") == "site-trigger-guides-button"
    end

    test "a link's id comes from where it goes, and `id` overrides it" do
      html = render_menu()
      assert attr_of(html, "#site-link-docs-start", "id") == "site-link-docs-start"
      assert attr_of(html, "#site-link-docs-theming", "id") == "site-link-docs-theming"
      assert attr_of(html, "#site-link-docs-start-link", "href") == "/docs/start"

      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.navigation_menu_link for="site" id="site-twin" href="/docs">Docs</.navigation_menu_link>
        """)

      assert attr_of(html, "ui-navigation-menu-link", "id") == "site-twin"
      assert attr_of(html, "a", "id") == "site-twin-link"
    end

    test "a value that is not id-safe is made safe in the ids only" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.navigation_menu_item for="t" value="two words">x</.navigation_menu_item>
        <.navigation_menu_content for="t" value="two words">x</.navigation_menu_content>
        """)

      assert attr_of(html, "ui-navigation-menu-item", "id") == "t-item-two-words"
      assert attr_of(html, "ui-navigation-menu-item", "value") == "two words"
      assert attr_of(html, "ui-navigation-menu-content", "id") == "t-content-two-words"
    end
  end

  describe "server state" do
    test "a menu without a viewport is an attrs wrapper, patched as usual" do
      html = render_menu()
      assert attr_of(html, "div#site", "data-moja-root") == "attrs"
      assert attr_of(html, "div#site", "data-moja-id") == "site"
      assert attr_of(html, "div#site", "phx-update") == nil
      assert "contents" in classes(html, "div#site")
      assert attr_of(html, "div#site", "data-moja-value") == ""
    end

    test "data-moja-value follows value, strings and atoms" do
      html = render_menu(%{value: "guides"})
      assert attr_of(html, "div#site", "data-moja-value") == "guides"
      assert attr_of(html, "ui-navigation-menu", "default-value") == "guides"

      html = render_menu(%{value: :reference})
      assert attr_of(html, "div#site", "data-moja-value") == "reference"
    end

    test "on_change becomes a push on the wrapper, with the target" do
      html = render_menu(%{on_change: "menu", target: "#panel"})
      [["push", push]] = JSON.decode!(attr_of(html, "div#site", "data-moja-on-change"))
      assert push["event"] == "menu"
      assert push["target"] == "#panel"
      assert attr_of(html, "div#site", "data-moja-on-open-change") == nil
    end

    test "with a viewport the wrapper is ignored, and a remount term gives it a new id" do
      html = render_menu(%{viewport: true})
      assert attr_of(html, "div[data-moja-root]", "phx-update") == "ignore"
      assert attr_of(html, "div[data-moja-root]", "id") == "site"
      assert attr_of(html, "div[data-moja-root]", "data-moja-id") == "site"

      one = render_menu(%{viewport: true, remount: "start"})
      two = render_menu(%{viewport: true, remount: "theming"})
      one_id = attr_of(one, "div[data-moja-root]", "id")
      assert String.starts_with?(one_id, "site-")
      refute one_id == attr_of(two, "div[data-moja-root]", "id")
      assert attr_of(one, "div[data-moja-root]", "data-moja-id") == "site"
      # The parts keep their ids, so tests and JS commands do not change.
      assert attr_of(one, "ui-navigation-menu", "id") == "site-nav"

      # Without a viewport the term is ignored: the menu is patched in place.
      html = render_menu(%{viewport: false, remount: "start"})
      assert attr_of(html, "div[data-moja-root]", "id") == "site"
    end
  end

  describe "parts" do
    test "every UI SDK part and the elements it binds carry the ignore list" do
      html = render_menu(%{viewport: true})

      for selector <-
            ~w(ui-navigation-menu ui-navigation-menu-list ui-navigation-menu-item
               ui-navigation-menu-trigger #site-trigger-guides-button
               ui-navigation-menu-content ui-navigation-menu-link #site-link-docs-start-link
               ui-navigation-menu-viewport ui-navigation-menu-indicator) do
        assert [%{"attrs" => @ignored}] = ignore_ops(html, selector), selector
      end
    end

    test "the root: the navigation element, named, with the hover options" do
      html = render_menu()
      assert attr_of(html, "ui-navigation-menu", "data-moja-el") == ""
      assert attr_of(html, "ui-navigation-menu", "open-on-hover") == "true"
      assert attr_of(html, "ui-navigation-menu", "delay") == nil
      assert attr_of(html, "ui-navigation-menu", "data-viewport") == "false"
      root = classes(html, "ui-navigation-menu")

      for c <-
            ~w(group/navigation-menu relative flex max-w-max flex-1 items-center
               justify-center w-full) do
        assert c in root, "root lacks #{c}"
      end

      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.navigation_menu id="s" open_on_hover={false} delay={400} close_delay={600}>
          <.navigation_menu_list for="s"><span /></.navigation_menu_list>
        </.navigation_menu>
        """)

      assert attr_of(html, "ui-navigation-menu", "open-on-hover") == "false"
      assert attr_of(html, "ui-navigation-menu", "delay") == "400"
      assert attr_of(html, "ui-navigation-menu", "close-delay") == "600"
    end

    test "the list and the item: shadcn's classes" do
      html = render_menu()

      for c <- ~w(group flex flex-1 list-none items-center justify-center gap-1),
          do: assert(c in classes(html, "ui-navigation-menu-list"), "list lacks #{c}")

      assert "relative" in classes(html, "#site-item-guides")
    end

    test "the trigger: shadcn's shape, UI SDK's state attributes, D7 focus, a Lucide chevron" do
      html = render_menu()
      trigger = classes(html, "#site-trigger-guides-button")

      for c <-
            ~w|group inline-flex h-9 w-max items-center justify-center rounded-md bg-background
               px-4 py-2 text-sm font-medium transition-[color,box-shadow]
               hover:bg-accent hover:text-accent-foreground focus:bg-accent
               focus:text-accent-foreground disabled:opacity-50
               data-open:bg-accent/50 data-open:text-accent-foreground
               data-open:hover:bg-accent data-open:focus:bg-accent| do
        assert c in trigger, "trigger lacks #{c}"
      end

      refute Enum.any?(trigger, &String.contains?(&1, "ring-ring/50"))
      refute Enum.any?(trigger, &String.contains?(&1, "outline-none"))
      refute Enum.any?(trigger, &String.contains?(&1, "data-[state="))
      assert attr_of(html, "#site-trigger-guides-button", "type") == "button"

      chevron = classes(html, "#site-trigger-guides-button svg")
      for c <- ~w(size-3 ms-1 transition group-data-open:rotate-180), do: assert(c in chevron)
      assert attr_of(html, "#site-trigger-guides-button svg", "aria-hidden") == "true"
      assert html =~ ~s(d="m6 9 6 6 6-6")
      refute Enum.any?(chevron, &String.starts_with?(&1, "ml-"))
    end

    test "a disabled trigger is disabled on the part and on its button" do
      html = render_menu()
      assert attr_of(html, "#site-trigger-reference", "disabled") == ""
      assert attr_of(html, "#site-trigger-reference-button", "disabled") == ""
      assert attr_of(html, "#site-trigger-guides", "disabled") == nil
      assert attr_of(html, "#site-trigger-guides-button", "disabled") == nil
    end

    test "the panel: hidden until UI SDK shows it, placed under its trigger, start edge, 6 px" do
      html = render_menu()
      assert attr_of(html, "#site-content-guides", "hidden") == ""
      assert attr_of(html, "#site-content-guides", "side") == "bottom"
      assert attr_of(html, "#site-content-guides", "align") == "start"
      assert attr_of(html, "#site-content-guides", "side-offset") == "6"
      assert attr_of(html, "#site-content-reference", "side-offset") == "10"

      content = classes(html, "#site-content-guides")

      for c <-
            ~w|w-max p-2 pe-2.5 start-0 top-0 group-data-[viewport=true]/navigation-menu:absolute
               group-data-[viewport=false]/navigation-menu:rounded-md
               group-data-[viewport=false]/navigation-menu:border
               group-data-[viewport=false]/navigation-menu:bg-popover
               group-data-[viewport=false]/navigation-menu:text-popover-foreground
               group-data-[viewport=false]/navigation-menu:shadow
               group-data-[viewport=false]/navigation-menu:overflow-hidden| do
        assert c in content, "panel lacks #{c}"
      end

      # The caller's class wins.
      assert "w-96" in classes(html, "#site-content-reference")
      refute "w-max" in classes(html, "#site-content-reference")
    end

    test "the viewport exists only with `viewport`: a rounded box, 6 px under the trigger" do
      refute render_menu() =~ "ui-navigation-menu-viewport"

      html = render_menu(%{viewport: true})
      assert attr_of(html, "ui-navigation-menu", "data-viewport") == "true"
      assert attr_of(html, "ui-navigation-menu-viewport", "id") == "site-viewport"
      assert attr_of(html, "ui-navigation-menu-viewport", "hidden") == ""
      assert attr_of(html, "ui-navigation-menu-viewport", "side") == "bottom"
      assert attr_of(html, "ui-navigation-menu-viewport", "align") == "start"
      assert attr_of(html, "ui-navigation-menu-viewport", "side-offset") == "6"

      viewport = classes(html, "ui-navigation-menu-viewport")

      for c <-
            ~w|rounded-md border bg-popover text-popover-foreground shadow overflow-hidden
               h-(--viewport-height) w-(--viewport-width) z-50 m-0| do
        assert c in viewport, "viewport lacks #{c}"
      end

      refute Enum.any?(viewport, &String.contains?(&1, "ring-ring/50"))
    end

    test "a link: shadcn's shape, current from the server, navigate, patch and href as on link/1" do
      html = render_menu(%{page: "start"})
      link = classes(html, "#site-link-docs-start-link")

      for c <-
            ~w|flex flex-col gap-1 rounded-sm p-2 text-sm hover:bg-accent focus:bg-accent
               aria-[current=page]:bg-accent/50 aria-[current=page]:text-accent-foreground| do
        assert c in link, "link lacks #{c}"
      end

      refute Enum.any?(link, &String.contains?(&1, "ring-ring/50"))
      refute Enum.any?(link, &String.contains?(&1, "outline-none"))

      assert attr_of(html, "#site-link-docs-start-link", "data-phx-link") == "patch"
      assert attr_of(html, "#site-link-docs-theming-link", "data-phx-link") == "redirect"
      assert attr_of(html, "#site-link-docs-link", "data-phx-link") == nil
      assert attr_of(html, "#site-link-docs-link", "href") == "/docs"

      # Current: on the part (UI SDK's `current`) and on the link, so the page
      # is marked before UI SDK's elements are defined.
      assert attr_of(html, "#site-link-docs-start", "current") == ""
      assert attr_of(html, "#site-link-docs-start-link", "aria-current") == "page"
      assert attr_of(html, "#site-link-docs-theming", "current") == nil
      assert attr_of(html, "#site-link-docs-theming-link", "aria-current") == nil

      html = render_menu(%{page: "theming"})
      assert attr_of(html, "#site-link-docs-theming-link", "aria-current") == "page"
      assert attr_of(html, "#site-link-docs-start-link", "aria-current") == nil
    end

    test "close_on_select is passed to UI SDK only when given" do
      html = render_menu()
      assert attr_of(html, "#site-link-docs", "close-on-select") == "true"
      assert attr_of(html, "#site-link-docs-start", "close-on-select") == nil
    end

    test "a top-level link takes the trigger's look; the caller's class wins" do
      html = render_menu()
      link = classes(html, "#site-link-docs-link")

      for c <- ~w(h-9 rounded-md px-4 py-2 text-sm font-medium bg-background inline-flex),
          do: assert(c in link, "top-level link lacks #{c}")

      refute "rounded-sm" in link
      refute "flex" in link
    end

    test "the indicator: a strip under the bar and a turned square" do
      html = render_menu()
      indicator = classes(html, "ui-navigation-menu-indicator")

      for c <- ~w(absolute top-full z-[1] flex h-1.5 items-end justify-center overflow-hidden) do
        assert c in indicator, "indicator lacks #{c}"
      end

      assert attr_of(html, "ui-navigation-menu-indicator", "follow-hover") == nil
      assert html =~ "rotate-45"
      assert html =~ "bg-border"

      assigns = %{}

      html =
        rendered_to_string(~H"""
        <.navigation_menu_indicator for="s" follow_hover />
        """)

      assert attr_of(html, "ui-navigation-menu-indicator", "follow-hover") == "true"
    end

    test "no physical direction utilities, no palette colours, no focus ring recipe of shadcn" do
      html = render_menu(%{viewport: true})

      for class <- all_classes(html) do
        refute Regex.match?(~r/^(-?)(ml|mr|pl|pr|left|right)-/, class), "physical: #{class}"
        refute class == "text-left" or class == "text-right", "physical: #{class}"
        refute String.contains?(class, "ring-ring/50"), class
        refute class in ~w(outline-none rounded), class
      end
    end
  end

  describe "text" do
    test "the navigation's name defaults to a translated word" do
      with_locale("en", fn ->
        assert attr_of(render_menu(), "ui-navigation-menu", "aria-label") == "Main"
      end)

      with_locale("sw", fn ->
        assert attr_of(render_menu(), "ui-navigation-menu", "aria-label") == "Kuu"
      end)
    end

    test "a label from the caller wins" do
      with_locale("sw", fn ->
        html = render_menu(%{label: "Docs"})
        assert attr_of(html, "ui-navigation-menu", "aria-label") == "Docs"
      end)
    end

    test "the basic example in English" do
      with_locale("en", fn ->
        html = render_component(MojaUI.Examples.NavigationMenu.Basic, id: "example")
        assert html =~ "Components"
        assert attr_of(html, "ui-navigation-menu", "aria-label") == "Site"
        assert attr_of(html, "ui-navigation-menu-viewport", "id") == "nav-basic-viewport"
      end)
    end

    test "the basic example in Kiswahili" do
      with_locale("sw", fn ->
        html = render_component(MojaUI.Examples.NavigationMenu.Basic, id: "example")
        assert html =~ "Vijenzi"
        assert html =~ "Nyaraka"
        assert attr_of(html, "ui-navigation-menu", "aria-label") == "Tovuti"
        refute html =~ ">Components<"
      end)
    end
  end

  describe "the examples (live components)" do
    test "the server owns the open item, and a person's choice reaches it" do
      {:ok, view, html} = live(build_conn(), "/examples/navigation_menu/server_state?locale=en")
      assert attr_of(html, "div#nav-server", "data-moja-value") == ""

      html = view |> element("#nav-server-open-billing") |> render_click()
      assert attr_of(html, "div#nav-server", "data-moja-value") == "billing"
      assert html =~ ~r/id="nav-server-value"[^>]*>billing</

      html =
        render_hook(with_target(view, "#example"), "changed", %{
          "id" => "nav-server",
          "value" => "settings"
        })

      assert attr_of(html, "div#nav-server", "data-moja-value") == "settings"
      assert html =~ ~r/id="nav-server-changes"[^>]*>1</

      html = view |> element("#nav-server-close") |> render_click()
      assert attr_of(html, "div#nav-server", "data-moja-value") == ""
    end

    test "the server moves the current link with the URL" do
      {:ok, view, html} = live(build_conn(), "/examples/navigation_menu/server_state?locale=en")
      assert attr_of(html, "#nav-server-link-page-profile-link", "aria-current") == "page"

      view |> element(~s(#nav-server-link-page-help-link)) |> render_click()
      html = render(view)
      assert attr_of(html, "#nav-server-link-page-help-link", "aria-current") == "page"
      assert attr_of(html, "#nav-server-link-page-help", "current") == ""
      assert attr_of(html, "#nav-server-link-page-profile-link", "aria-current") == nil
      assert attr_of(html, "#nav-server-link-page-profile", "current") == nil
      assert html =~ ~r/id="nav-server-page"[^>]*>help</
    end

    test "the viewport example mounts the menu again for a new page" do
      {:ok, view, html} = live(build_conn(), "/examples/navigation_menu/viewport?locale=en")
      first = attr_of(html, "div[data-moja-root]", "id")
      assert String.starts_with?(first, "nav-viewport-")

      view |> element(~s(#nav-viewport-link-page-security-link)) |> render_click()
      html = render(view)
      refute attr_of(html, "div[data-moja-root]", "id") == first
      assert attr_of(html, "#nav-viewport-link-page-security-link", "aria-current") == "page"
    end
  end

  # Every class on every element of the rendered menu.
  defp all_classes(html) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("[class]")
    |> LazyHTML.attribute("class")
    |> Enum.flat_map(&String.split/1)
    |> Enum.uniq()
  end
end
