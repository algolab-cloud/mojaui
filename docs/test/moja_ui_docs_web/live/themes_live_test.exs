defmodule MojaUIDocsWeb.ThemesLiveTest do
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias MojaUI.Theme
  alias MojaUIDocs.ThemeBuilder

  @default Theme.encode(%Theme{})

  defp code(fields), do: Theme.encode(struct!(Theme, fields))
  defp css(view), do: view |> element("#theme-builder") |> render() |> attribute("data-css")
  defp now(view), do: view |> element("#theme-builder") |> render() |> attribute("data-code")

  defp attribute(html, name) do
    html |> LazyHTML.from_fragment() |> LazyHTML.attribute(name) |> hd()
  end

  defp choose(view, field, value),
    do: view |> element("#side-#{field}-form") |> render_change(%{field => value})

  defp press(view, event),
    do: view |> element(~s(#side-body ~ div button[phx-click=#{event}])) |> render_click()

  describe "the page" do
    test "in English", %{conn: conn} do
      {:ok, view, html} = live(conn, "/themes?locale=en")
      assert html =~ "Theme builder"
      assert has_element?(view, "aside", "Base colour")
      assert has_element?(view, "aside", "Get code")
      assert has_element?(view, ~s(iframe[title="Preview, light"]))
      refute has_element?(view, "#docs-sidebar")

      # Nobody chose yet, so the frame takes the site's mode, and the browser says which.
      refute has_element?(view, "iframe[src*='theme=']")
      render_hook(view, "site-mode", %{"mode" => "dark"})
      assert has_element?(view, ~s(iframe[title="Preview, dark"]))
      assert has_element?(view, "button[phx-click=view][value=dark][aria-pressed=true]")
    end

    test "in Kiswahili, with no English left in the panel", %{conn: conn} do
      {:ok, view, _} = live(conn, "/themes?locale=sw")

      for panel <- ~w(choices colours checks) do
        html = view |> element("aside button[value=#{panel}]") |> render_click()

        for word <- ["Base colour", "Contrast", "Get code", "Own colours", "pairs", "Undo"],
            do: refute(html =~ word, "#{word} is in the #{panel} panel")
      end

      assert has_element?(view, "aside", "Pata msimbo")
    end

    test "every field, choice and token group has a Kiswahili name" do
      Gettext.with_locale(MojaUIDocs.Gettext, "en", fn ->
        for field <- Theme.fields(),
            do: assert(ThemeBuilder.choice(field, hd(Theme.options(field))))
      end)

      # Names of fonts and these words are the same in both languages.
      for field <- Theme.fields() -- [:heading, :font], id <- Theme.options(field) do
        [en, sw] =
          for locale <- ~w(en sw),
              do:
                Gettext.with_locale(MojaUIDocs.Gettext, locale, fn ->
                  {ThemeBuilder.choice(field, id), ThemeBuilder.field(field),
                   ThemeBuilder.about(field)}
                end)

        for {a, b} <- Enum.zip(Tuple.to_list(en), Tuple.to_list(sw)),
            do: assert(a != b, "#{a} is not translated")
      end

      groups = Enum.flat_map(ThemeBuilder.token_groups(), &elem(&1, 1))
      assert Enum.sort(groups) == Enum.sort(Theme.colour_tokens())
    end
  end

  describe "choices" do
    test "a choice is in the address, the rules and the preview", %{conn: conn} do
      {:ok, view, _} = live(conn, "/themes")
      choose(view, :accent, "teal")
      assert_patch(view, "/themes/" <> code(accent: "teal"))
      assert css(view) =~ "--primary: #{Theme.values(%Theme{accent: "teal"}).light["primary"]}"
      assert has_element?(view, ~s(#side-accent-form input[value=teal][checked]))
    end

    test "a value that is no choice changes nothing", %{conn: conn} do
      {:ok, view, _} = live(conn, "/themes")
      render_change(view, "choose", %{"_target" => ["accent"], "accent" => "plaid"})
      render_change(view, "choose", %{"_target" => ["own"], "own" => "teal"})
      render_click(view, "lock", %{"field" => "nothing"})
      assert now(view) == @default
    end

    test "scene, mode and locks are in the address and survive a reload", %{conn: conn} do
      path = "/themes/#{code(base: "stone")}?scene=forms&view=both&lock=base"
      {:ok, view, _} = live(conn, path)
      assert has_element?(view, ~s(iframe#preview-light-forms))
      assert has_element?(view, ~s(iframe#preview-dark-forms))
      assert has_element?(view, ~s(aside button[phx-value-field=base][aria-pressed=true]))
      view |> element("aside button[phx-value-field=font]") |> render_click()
      assert_patch(view, "/themes/#{code(base: "stone")}?scene=forms&view=both&lock=base%2Cfont")
    end

    test "nonsense in the address shows the standard theme and says so", %{conn: conn} do
      {:ok, view, _} = live(conn, "/themes/rubbish?scene=x&view=y&lock=z&locale=en")
      assert has_element?(view, "[role=alert]", "This is not a preset code")
      assert now(view) == @default
      {:ok, view, _} = live(conn, "/themes/c1HvWXNBcL?locale=en")
      assert has_element?(view, "[role=alert]", "newer version")
    end
  end

  describe "fonts" do
    test "are in groups, each name in letters of its own", %{conn: conn} do
      {:ok, view, _} = live(conn, "/themes?locale=en")

      for {kind, name, font} <- [
            {"sans", "Sans serif", "Inter"},
            {"serif", "Serif", "Lora"},
            {"mono", "Monospace", "JetBrains Mono"}
          ] do
        group = "#side-font-form [role=group][aria-labelledby=side-font-#{kind}]"
        assert has_element?(view, "#side-font-#{kind}", name)
        assert has_element?(view, "#{group} label", font)
      end

      assert has_element?(view, "#side-font-form span[style*=sample-lora]", "Lora")
    end

    test "every font has its small file, and it is small" do
      dir = Path.expand("../../../priv/static/fonts/names", __DIR__)
      css = File.read!(Path.expand("../../../assets/css/font-names.css", __DIR__))

      for id <- MojaUI.Theme.options(:font), id != "system" do
        assert File.stat!(Path.join(dir, id <> ".woff2")).size < 4096
        assert css =~ ~s("sample-#{id}")
      end
    end
  end

  describe "steps" do
    test "undo, redo and reset", %{conn: conn} do
      {:ok, view, _} = live(conn, "/themes")
      assert has_element?(view, "aside button[phx-click=undo][disabled]")
      choose(view, :base, "sand")
      choose(view, :menu, "inverted")
      both = code(base: "sand", menu: "inverted")
      assert now(view) == both
      press(view, "undo")
      assert now(view) == code(base: "sand")
      press(view, "undo")
      assert now(view) == @default
      press(view, "redo")
      press(view, "redo")
      assert now(view) == both
      press(view, "reset")
      assert now(view) == @default
      press(view, "undo")
      assert now(view) == both
      # A new choice after an undo ends what could be redone.
      press(view, "undo")
      choose(view, :base, "zinc")
      assert has_element?(view, "aside button[phx-click=redo][disabled]")
    end

    test "shuffle leaves what is locked", %{conn: conn} do
      {:ok, view, _} =
        live(conn, "/themes/#{code(font: "lora", accent: "rose")}?lock=font,accent")

      seen =
        for _ <- 1..12 do
          press(view, "shuffle")
          {:ok, theme} = Theme.decode(now(view))
          assert {theme.font, theme.accent} == {"lora", "rose"}
          theme.base
        end

      assert length(Enum.uniq(seen)) > 1
    end

    test "steps kept by the tab come back, only for the same theme and only real codes", %{
      conn: conn
    } do
      code = code(base: "sand")
      {:ok, view, _} = live(conn, "/themes/" <> code)
      render_hook(view, "restore", %{"code" => @default, "past" => [@default], "future" => []})
      assert has_element?(view, "aside button[phx-click=undo][disabled]")

      render_hook(view, "restore", %{
        "code" => code,
        "past" => ["<x>", 7, @default],
        "future" => "no"
      })

      press(view, "undo")
      assert now(view) == @default
      assert has_element?(view, "aside button[phx-click=undo][disabled]")
    end
  end

  describe "own colours and contrast" do
    setup %{conn: conn} do
      {:ok, view, _} = live(conn, "/themes?locale=en")
      view |> element("aside button[value=colours]") |> render_click()
      %{view: view}
    end

    defp type(view, mode, token, text) do
      view
      |> element("#side-colours-#{mode}")
      |> render_change(%{"_target" => ["text", token], "text" => %{token => text}})
    end

    test "hex and oklch, per mode, and back", %{view: view} do
      type(view, :light, "primary", "#0F766E")
      assert now(view) == code(own: %{{:light, "primary"} => "#0f766e"})
      view |> element(~s(aside button[phx-click=colour-mode][value=dark])) |> render_click()
      type(view, :dark, "primary", "oklch(0.8 0.1 180)")
      {:ok, theme} = Theme.decode(now(view))
      assert %{{:light, "primary"} => "#0f766e", {:dark, "primary"} => _} = theme.own

      view
      |> element(~s(aside button[phx-click=drop-colour][phx-value-token=primary]))
      |> render_click()

      assert now(view) == code(own: %{{:light, "primary"} => "#0f766e"})
    end

    test "what is no colour is said beside it and changes nothing", %{view: view} do
      html = type(view, :light, "primary", "url(x)")
      assert html =~ "Not a colour"
      assert has_element?(view, ~s{#side-light-primary-text[aria-invalid][value="url(x)"]})
      assert now(view) == @default
      type(view, :light, "nothing", "#fff")
      assert now(view) == @default
      type(view, :light, "primary", "#123456")
      refute render(view) =~ "Not a colour"
    end

    test "a pair that fails is named, and the offer mends it", %{view: view} do
      type(view, :light, "primary", "#bbbbbb")
      html = view |> element("aside button[value=checks]") |> render_click()
      assert html =~ "pairs fail"
      assert has_element?(view, "#side-failures", "primary-foreground")

      for _ <- 1..40, has_element?(view, "#side-failures button[phx-click=mend]") do
        view |> element("#side-failures li:first-child button[phx-click=mend]") |> render_click()
      end

      refute has_element?(view, "#side-failures")
      assert render(view) =~ "All 144 pairs pass"
    end
  end

  describe "code" do
    test "the commands, the file and the task for a tool", %{conn: conn} do
      theme = %Theme{font: "lora", accent: "teal"}
      code = Theme.encode(theme)
      {:ok, view, _} = live(conn, "/themes/#{code}?locale=en")
      html = view |> element("aside button[phx-value-name=code]") |> render_click()
      text = html |> LazyHTML.from_fragment() |> LazyHTML.text()
      assert text =~ "mix moja_ui.init --preset #{code}"
      assert text =~ "mix moja_ui.theme #{code}"
      assert text =~ "lora-latin.woff2"
      assert text =~ "@font-face"
      assert text =~ "The preset code is #{code}"
      render_hook(view, "dialog", %{"open" => false})
      refute has_element?(view, "#get-code-tabs")
    end

    test "a theme without a font says nothing of fonts", %{conn: conn} do
      {:ok, view, _} = live(conn, "/themes")
      refute view |> element("aside button[phx-value-name=code]") |> render_click() =~ "woff2"
      refute ThemeBuilder.prompt(%Theme{}, @default) =~ "font"
    end

    test "a pasted code or link opens; anything else is refused in words", %{conn: conn} do
      code = code(style: "sharp")
      {:ok, view, _} = live(conn, "/themes?locale=en")

      for {text, wanted} <- [
            {" #{code} ", code},
            {"https://host/themes/#{@default}?view=dark", @default}
          ] do
        view |> element("aside button[phx-value-name=open]") |> render_click()
        view |> element("#open-code-form") |> render_submit(%{"code" => text})
        assert now(view) == wanted
        refute has_element?(view, "#open-code-form")
      end

      view |> element("aside button[phx-value-name=open]") |> render_click()
      html = view |> element("#open-code-form") |> render_submit(%{"code" => "hello"})
      assert html =~ "This is not a preset code"
      assert now(view) == @default
    end

    test "the file to download is the theme file with the preset's values", %{conn: conn} do
      code = code(base: "olive", radius: "large")
      conn = get(conn, "/theme/#{code}/moja_ui.css")

      assert get_resp_header(conn, "content-disposition") == [
               ~s(attachment; filename="moja_ui.css")
             ]

      body = response(conn, 200)
      {:ok, theme} = Theme.decode(code)
      assert {:ok, %{root: root}} = Theme.Stylesheet.read(body)
      assert root["radius"] == Theme.values(theme).shared["radius"]
      assert body =~ "@theme inline"
      assert_error_sent 404, fn -> get(build_conn(), "/theme/rubbish/moja_ui.css") end
    end
  end

  describe "the preview" do
    test "each scene, in both languages, with the preset's rules", %{conn: conn} do
      code = code(accent: "teal", font: "inter")

      for scene <- MojaUIDocsWeb.ThemePreviewLive.scenes(), locale <- ~w(en sw) do
        {:ok, view, html} =
          live(conn, "/theme-preview/#{scene}?preset=#{code}&theme=dark&locale=#{locale}")

        assert has_element?(view, "#scene-#{scene}")
        assert html =~ ~s(data-theme="dark")
        assert html =~ "--primary: #{Theme.values(%Theme{accent: "teal"}).light["primary"]}"
        assert html =~ "/fonts/inter-latin.woff2"
        if locale == "sw", do: refute(html =~ ~r/Save|Sales|Cancel|Payments|Customer/)
      end

      assert_error_sent 404, fn -> get(build_conn(), "/theme-preview/nothing") end
    end
  end
end
