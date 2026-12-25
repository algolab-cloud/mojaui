defmodule MojaUIDocsWeb.AiGroupTest do
  # The pieces for AI chat: a group of their own in the menu and on /components, and
  # pages that say what to add.
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias MojaUIDocs.{Nav, Registry}

  defp patterns,
    do: for(%{"group" => "ai", "docs_only" => true} = e <- Registry.components(), do: e)

  test "the group is in the menu, on /components, and in neither of the others", %{conn: conn} do
    paths = Enum.map(Nav.ai(), & &1.path)
    assert "/components/prompt_input" in paths and "/components/tool" in paths
    assert paths -- Enum.map(Nav.components() ++ Nav.blocks(), & &1.path) == paths

    {:ok, view, _html} = live(conn, "/components?locale=en")
    for path <- paths, do: assert(has_element?(view, ~s(#all-ai a[href="#{path}"])))
  end

  test "a pattern gives the command for its parts and links to them", %{conn: conn} do
    assert length(patterns()) == 19

    for %{"name" => name, "depends_on" => parts} <- patterns() do
      {:ok, view, html} = live(conn, "/components/#{name}?locale=en")
      assert html =~ "mix moja_ui.add #{Enum.join(parts, " ")}"
      refute html =~ "mix moja_ui.add #{name}<"

      for part <- parts,
          do: assert(has_element?(view, ~s(#made-of a[href="/components/#{part}"])))
    end
  end

  test "the page as text has the same command" do
    body = build_conn() |> get("/components/tool.md") |> response(200)
    assert body =~ "mix moja_ui.add trace code_block"
    refute body =~ "mix moja_ui.add tool"
  end
end
