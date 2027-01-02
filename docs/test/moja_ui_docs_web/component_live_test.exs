defmodule MojaUI.Components.DocsFixture do
  @moduledoc false
  use Phoenix.Component

  attr :id, :string, required: true, doc: "The id of the root."
  attr :variant, :string, default: "default", values: ~w(default outline)
  attr :rest, :global
  slot :inner_block, required: true

  slot :item, doc: "One row." do
    attr :value, :string, required: true
  end

  def docs_fixture(assigns) do
    ~H"""
    <div id={@id} {@rest}>{render_slot(@inner_block)}</div>
    """
  end

  attr :class, :any, default: nil
  def docs_fixture_part(assigns), do: ~H"<span class={@class}></span>"
end

defmodule MojaUIDocsWeb.ComponentLiveTest do
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias MojaUIDocsWeb.DocComponents

  test "renders the attribute and slot tables of a component", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/components/docs_fixture")

    assert has_element?(view, "#api-docs_fixture h3", "<.docs_fixture>")
    assert has_element?(view, "#attrs-docs_fixture tr[data-attr=id]", "The id of the root.")

    assert has_element?(
             view,
             "#attrs-docs_fixture tr[data-attr=variant]",
             ~s("default" | "outline")
           )

    assert has_element?(view, "#attrs-docs_fixture tr[data-attr=rest]")
    assert has_element?(view, "#slots-docs_fixture tr[data-slot=item]", "value")
    assert has_element?(view, "#attrs-docs_fixture_part tr[data-attr=class]")
    assert has_element?(view, "#install pre", "mix moja_ui.add docs_fixture")
  end

  test "the table headings follow the locale", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/components/docs-fixture?locale=sw")
    assert has_element?(view, "#attrs-docs_fixture th", "Sifa")
    assert has_element?(view, "#attrs-docs_fixture th", "Chaguo-msingi")
  end

  describe "the order of a page" do
    test "the first example comes before everything else", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/components/button")

      assert order(render(view), [
               ~s(id="component-description"),
               ~s(id="preview"),
               ~s(id="example-demo"),
               ~s(id="install"),
               ~s(id="examples"),
               ~s(id="about"),
               ~s(id="component-meta"),
               ~s(id="api"),
               ~s(id="keyboard")
             ])

      assert has_element?(view, "#preview #example-demo #code-demo-start pre")
      refute has_element?(view, "#preview h3")
    end

    test "a block shows its preview first, in both languages", %{conn: conn} do
      for locale <- ~w(en sw) do
        {:ok, view, _html} = live(conn, "/components/sign_in_simple?locale=#{locale}")

        assert order(render(view), [
                 ~s(id="component-description"),
                 ~s(id="preview"),
                 ~s(id="install"),
                 ~s(id="about")
               ])
      end
    end

    test "the description is not said a second time below", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/components/select?locale=en")
      refute has_element?(view, "#about", "A button that opens a list of options")
      assert has_element?(view, "#about", "The behaviour (opening, keyboard")

      {:ok, view, _html} = live(build_conn(), "/components/select?locale=sw")
      refute has_element?(view, "#about", "Kitufe kinachofungua orodha ya machaguo")
      assert has_element?(view, "#about", "Tabia yake (kufungua, kibodi")
    end

    test "code samples of the moduledoc are code blocks", %{conn: conn} do
      for locale <- ~w(en sw) do
        {:ok, view, _html} = live(conn, "/components/command?locale=#{locale}")
        assert has_element?(view, "#about pre code", ~s(<.command_input for="palette" />))
        refute has_element?(view, "#about p", "<.command_input for=")
      end
    end
  end

  test "the icon page shows its example, its source and its registry facts", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/components/icon")
    assert has_element?(view, "#example-basic svg")
    assert has_element?(view, "#example-basic pre", "MyAppWeb.IconBasic")
    assert has_element?(view, "#component-meta [data-class=a]")
    assert has_element?(view, "#docs-nav a[href='/components/icon']")
  end

  test "the source of an example is folded until it is asked for", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/components/dialog?locale=en")
    refute has_element?(view, "#example-basic pre", "dialog_footer")
    assert has_element?(view, "#code-basic-toggle[aria-expanded=false]", "View code")

    view |> element("#code-basic-toggle") |> render_click()
    assert has_element?(view, "#code-basic-toggle[aria-expanded=true]", "Hide code")
    assert has_element?(view, "#code-basic-source pre", "dialog_footer")
    assert has_element?(view, "#code-basic-source .hl-k", "defmodule")
    # The other examples stay as they were.
    assert has_element?(view, "#code-form-toggle[aria-expanded=false]")

    view |> element("#code-basic-toggle") |> render_click()
    refute has_element?(view, "#code-basic-source")
  end

  test "manual installation names what the component needs", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/components/dialog?locale=en")
    assert has_element?(view, "#install-manual a[href='/components/button']", "Button")
    assert has_element?(view, "#install-scripts", ~s(import "moja_ui/dialog"))
    assert has_element?(view, "#install-manual", "lib/my_app_web/components/ui/dialog.ex")

    view |> element("#install-source-toggle") |> render_click()
    assert has_element?(view, "#install-source", "defmodule MyAppWeb.Components.UI.Dialog")
    assert has_element?(view, "#install-source", "backend: MyAppWeb.Gettext")
    refute has_element?(view, "#install-source", "MojaUI.Host.Gettext")
  end

  test "every entry of On this page has its place on the page", %{conn: conn} do
    for path <- ~w(/components /components/dialog /components/sidebar /docs/forms) do
      {:ok, view, _html} = live(conn, path)
      ids = Regex.scan(~r/href="#([^"]+)" data-level/, view |> element("#toc") |> render())
      assert ids != []
      for [_, id] <- ids, do: assert(has_element?(view, "[id='#{id}']"), "#{path}: no ##{id}")
    end
  end

  test "an unknown component is a 404", %{conn: conn} do
    assert_error_sent 404, fn -> get(conn, "/components/no_such_component_x") end
    assert_error_sent 404, fn -> get(build_conn(), "/components/..") end
  end

  test "the Kiswahili keyboard note shows code, not raw backticks", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/components/badge?locale=sw")
    assert has_element?(view, "#keyboard p code", "Tab")
    refute render(view) =~ "`"
  end

  describe "the ## Keyboard section" do
    test "is parsed into a pattern and rows" do
      doc = """
      A menu.

      ## Keyboard

      Pattern: Menu Button

      | Key | Action |
      |---|---|
      | `Enter`, `Space` | Opens the menu |
      | `Escape` | Closes the menu |

      ## Notes

      After.
      """

      {rest, kb} = DocComponents.split_keyboard(doc)
      assert kb.pattern == "Menu Button"
      assert kb.rows == [["`Enter`, `Space`", "Opens the menu"], ["`Escape`", "Closes the menu"]]
      assert rest =~ "A menu."
      assert rest =~ "## Notes"
      refute rest =~ "Pattern:"
    end

    test "keeps the no-keys line" do
      {_rest, kb} =
        DocComponents.split_keyboard(
          "X.\n\n## Keyboard\n\nPattern: none\n\nNo keys of its own.\n"
        )

      assert kb == %{pattern: "none", rows: [], note: "No keys of its own."}
    end

    test "is nil when the moduledoc has none" do
      assert {"X.", nil} = DocComponents.split_keyboard("X.")
    end
  end

  test "markdown keeps the lines of an indented sample and joins a list item's" do
    html =
      "Text:\n\n    <.a>\n      <.b />\n\n    </.a>\n\n- one\n  more\n- two"
      |> DocComponents.render_markdown()
      |> Phoenix.HTML.safe_to_string()

    assert html =~ "<code>&lt;.a&gt;\n  &lt;.b /&gt;\n\n&lt;/.a&gt;</code></pre>"
    assert html =~ "<li>one more</li><li>two</li>"
  end

  test "only the first sentence of a prose lead is left out" do
    alias MojaUIDocs.ComponentPage

    assert ComponentPage.drop_lead("A `a.b` box, e.g. One. It grows.\n\nMore.") ==
             "It grows.\n\nMore."

    assert ComponentPage.drop_lead("A box.\n\nMore.\n") == "More.\n"
    assert ComponentPage.drop_lead("    code. Here") == "    code. Here"
  end

  defp order(html, marks) do
    places = Enum.map(marks, &(html |> :binary.match(&1) |> elem(0)))
    places == Enum.sort(places)
  end

  test "markdown escapes raw HTML and renders code, bold and lists" do
    html =
      "**Bold** and `<b>` <script>x</script>\n\n- one\n- two"
      |> DocComponents.render_markdown()
      |> Phoenix.HTML.safe_to_string()

    assert html =~ "<strong>Bold</strong>"
    assert html =~ "&lt;b&gt;</code>"
    assert html =~ "&lt;script&gt;"
    assert html =~ "<li>one</li><li>two</li>"
  end

  test "a page has the code and the reference of LiveView and of Go", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/components/slider?locale=en")

    # The stylesheet shows one of them, by the choice that the browser keeps.
    assert has_element?(
             view,
             "#edition-switch [data-choice=liveview][aria-pressed=true]",
             "LiveView"
           )

    assert has_element?(view, "#edition-switch [data-choice=go][aria-pressed=false]", "Go")

    view |> element("[data-edition=go] #go-basic-toggle") |> render_click()
    assert has_element?(view, "#go-basic-source .hl-t", "@ui.Slider")
    assert has_element?(view, "[data-edition=liveview] #code-basic-toggle[aria-expanded=false]")

    assert has_element?(view, "[data-edition=go] #install-go-command", "go get")
    assert has_element?(view, "[data-edition=liveview] #install-tabs")
    assert has_element?(view, "[data-edition=liveview]#api-slider #attrs-slider")
    assert has_element?(view, "[data-edition=go]#go-Slider tr[data-field=MinDistance]", "float64")
    assert has_element?(view, "#toc li[data-edition=go] a[href='#go-Slider']")

    # What is true of both is shown to both.
    assert has_element?(view, "#usage-text [data-edition=liveview] h2#usage")
    refute has_element?(view, "#usage-text [data-edition] h2#accessibility")
    assert has_element?(view, "#usage-text h2#accessibility")
  end

  test "in Kiswahili the Go reference is in Kiswahili where the other one is", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/components/slider?locale=sw")
    assert has_element?(view, "#go-Slider th", "Sehemu")
    assert has_element?(view, "#go-Slider tr", "Jina la sehemu kwenye fomu.")
  end
end
