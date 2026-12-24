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
      path =
        Path.join(
          System.tmp_dir!(),
          "moja_docs_registry_#{System.unique_integer([:positive])}.json"
        )

      File.write!(path, ~s({"components": [
        {"name": "zeta", "class": "c", "js_gz_kb": 12.5},
        {"name": "alpha", "class": "a"},
        {"name": "page_block", "class": "a", "block": true}
      ]}))

      Application.put_env(:moja_ui_docs, :registry_path, path)

      on_exit(fn ->
        Application.delete_env(:moja_ui_docs, :registry_path)
        File.rm(path)
      end)

      :ok
    end

    test "serves that file and builds the navigation by class", %{conn: conn} do
      assert %{"components" => [_, _, _]} = conn |> get("/r/registry.json") |> json_response(200)

      {:ok, view, _html} = live(build_conn(), "/docs/installation?locale=en")
      assert has_element?(view, "#docs-nav [data-class=a] a[href='/components/alpha']")
      assert has_element?(view, "#docs-nav [data-class=c] a[href='/components/zeta']")
      assert has_element?(view, "#docs-nav [data-class=c] h2", "Widgets")

      assert has_element?(
               view,
               "#docs-nav [data-class=blocks] a[href='/components/page_block']"
             )

      assert has_element?(view, "#docs-nav [data-class=blocks] h2", "Blocks")
      refute has_element?(view, "#docs-nav [data-class=a] a[href='/components/page_block']")

      {:ok, view, _html} = live(build_conn(), "/docs/installation?locale=sw")
      assert has_element?(view, "#docs-nav [data-class=blocks] h2", "Sehemu tayari")
    end
  end
end
