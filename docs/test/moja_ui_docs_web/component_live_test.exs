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

  test "the icon page shows its example, its source and its registry facts", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/components/icon")
    assert has_element?(view, "#example-basic h3", "Built-in icons")
    assert has_element?(view, "#example-basic svg")
    assert has_element?(view, "#example-basic pre", "MojaUI.Examples.Icon.Basic")
    assert has_element?(view, "#component-meta [data-class=a]")
    assert has_element?(view, "#docs-nav a[href='/components/icon']")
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
end
