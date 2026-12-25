defmodule MojaUIDocsWeb.RegistryControllerTest do
  # Changes the application env, so not async.
  use MojaUIDocsWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  test "GET /r/registry.json returns the registry as JSON", %{conn: conn} do
    conn = get(conn, "/r/registry.json")
    assert response_content_type(conn, :json) =~ "application/json"
    assert %{"components" => components} = json_response(conn, 200)
    assert is_list(components)
    assert conn.resp_body == File.read!(MojaUIDocs.Registry.path())
  end

  describe "with a fixture registry" do
    setup do
      dir =
        Path.join(System.tmp_dir!(), "moja_docs_registry_#{System.unique_integer([:positive])}")

      path = Path.join(dir, "registry.json")
      docs = Path.join(dir, "docs")
      File.mkdir_p!(docs)

      File.write!(path, ~s({"components": [
        {"name": "zeta", "class": "c", "js_gz_kb": 12.5},
        {"name": "alpha", "class": "a"},
        {"name": "page_block", "class": "a", "block": true}
      ]}))

      Application.put_env(:moja_ui_docs, :registry_path, path)

      on_exit(fn ->
        Application.delete_env(:moja_ui_docs, :registry_path)
        File.rm_rf!(dir)
      end)

      {:ok, path: path, docs: docs}
    end

    test "serves that file and builds the navigation, A to Z", %{conn: conn} do
      assert %{"components" => [_, _, _]} = conn |> get("/r/registry.json") |> json_response(200)

      {:ok, view, _html} = live(build_conn(), "/docs/installation?locale=en")
      nav = view |> element("#docs-nav [data-section=components]") |> render()
      assert [["Alpha"], ["Zeta"]] = Regex.scan(~r/>\s*(Alpha|Zeta)\s*</, nav, capture: [1])
      assert has_element?(view, "#docs-nav [data-section=components] a[href='/components/zeta']")

      assert has_element?(
               view,
               "#docs-nav [data-section=blocks] a[href='/components/page_block']",
               "Page Block"
             )

      assert has_element?(view, "#docs-nav [data-section=blocks] h2", "Blocks")
      refute has_element?(view, "#docs-nav [data-section=components] a[href$=page_block]")

      {:ok, view, _html} = live(build_conn(), "/docs/installation?locale=sw")
      assert has_element?(view, "#docs-nav [data-section=blocks] h2", "Sehemu tayari")
    end

    test "the examples follow the order of the entry, the first is the main one", %{path: path} do
      File.write!(path, ~s({"components": [
        {"name": "button", "class": "a", "examples": ["link", "variants", "icon"]}
      ]}))

      {:ok, view, _html} = live(build_conn(), "/components/button?locale=en")
      assert has_element?(view, "#preview #example-link")

      assert ["variants", "icon" | _] =
               Regex.scan(~r/id="example-([a-z]+)"/, view |> element("#examples") |> render(),
                 capture: [1]
               )
               |> List.flatten()
    end

    test "the usage text stands between the installation and the examples", %{docs: docs} do
      File.write!(Path.join(docs, "alpha.usage.md"), """
      ## Usage

      ```heex
      <.alpha id="a" />
      ```

      ## Composition

      Built from **parts**.
      """)

      {:ok, view, html} = live(build_conn(), "/components/alpha?locale=en")
      assert has_element?(view, "#toc a[href='#usage']", "Usage")
      assert has_element?(view, "#toc a[href='#composition']", "Composition")
      assert has_element?(view, "h2#usage")
      assert has_element?(view, "#usage-text .hl-t", "<.alpha")
      assert :binary.match(html, ~s(id="install")) < :binary.match(html, ~s(id="usage-text"))
      assert response(get(build_conn(), "/components/alpha.md"), 200) =~ "Built from **parts**."

      # Kiswahili falls back to English until its own file is there.
      {:ok, view, _html} = live(build_conn(), "/components/alpha?locale=sw")
      assert has_element?(view, "h2#usage")
      File.write!(Path.join(docs, "alpha.usage.sw.md"), "## Matumizi\n\nHivi.\n")
      {:ok, view, _html} = live(build_conn(), "/components/alpha?locale=sw")
      assert has_element?(view, "h2#matumizi")
      refute has_element?(view, "h2#usage")
    end
  end
end
