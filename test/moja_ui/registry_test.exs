defmodule MojaUI.RegistryTest do
  use ExUnit.Case, async: true

  alias MojaUI.Registry

  doctest MojaUI.Registry

  @fixture Path.expand("../fixtures/registry/registry.json", __DIR__)

  defp names({:ok, entries}), do: Enum.map(entries, & &1["name"])

  describe "load/1" do
    test "reads a registry file" do
      assert {:ok, %{"components" => components}} = Registry.load(@fixture)
      assert Enum.map(components, & &1["name"]) == ["button", "icon", "select", "data-table"]
    end

    test "reports a missing file and a file that is not a registry" do
      assert {:error, {:read, "nope.json", :enoent}} = Registry.load("nope.json")

      path = Path.join(System.tmp_dir!(), "moja_ui_not_registry_#{System.unique_integer()}.json")
      File.write!(path, ~s({"other": []}))
      on_exit(fn -> File.rm(path) end)
      assert {:error, {:decode, ^path, :not_a_registry}} = Registry.load(path)
    end
  end

  test "load/0 reads the registry shipped in priv" do
    assert {:ok, %{"components" => components}} = Registry.load()
    assert is_list(components)
  end

  describe "resolve/2" do
    setup do
      {:ok, registry} = Registry.load(@fixture)
      %{registry: registry}
    end

    test "puts dependencies first: select needs icon", %{registry: registry} do
      assert names(Registry.resolve(registry, ["select"])) == ["icon", "select"]
    end

    test "lists each component once, dependencies before dependants", %{registry: registry} do
      assert names(Registry.resolve(registry, ["data-table", "select", "icon"])) ==
               ["button", "icon", "select", "data-table"]
    end

    test "accepts a list of entries", %{registry: registry} do
      assert names(Registry.resolve(registry["components"], ["button"])) == ["button"]
    end

    test "returns an error for an unknown name", %{registry: registry} do
      assert Registry.resolve(registry, ["select", "nope"]) == {:error, {:unknown, "nope"}}
    end

    test "returns an error for an unknown dependency" do
      entries = [%{"name" => "select", "depends_on" => ["icon"]}]
      assert Registry.resolve(entries, ["select"]) == {:error, {:unknown, "icon"}}
    end

    test "returns the loop for a cycle" do
      entries = [
        %{"name" => "alpha", "depends_on" => ["beta"]},
        %{"name" => "beta", "depends_on" => ["gamma"]},
        %{"name" => "gamma", "depends_on" => ["alpha"]}
      ]

      assert Registry.resolve(entries, ["alpha"]) ==
               {:error, {:cycle, ["alpha", "beta", "gamma", "alpha"]}}

      self_loop = [%{"name" => "solo", "depends_on" => ["solo"]}]
      assert Registry.resolve(self_loop, ["solo"]) == {:error, {:cycle, ["solo", "solo"]}}
    end
  end

  describe "rewrite/2" do
    @source """
    defmodule MojaUI.Components.Button do
      use MojaUI.Component
      use Gettext, backend: MojaUI.Host.Gettext
      alias MojaUI.ComponentsExtra
      alias MojaUI.Components
      # MojaUI.Host.GettextLike stays
      def x, do: Foo.MojaUI.Components.Bar
    end
    """

    test "replaces the namespace and the Gettext backend, whole names only" do
      assert Registry.rewrite(@source,
               namespace: "MyAppWeb.Components.UI",
               gettext: "MyAppWeb.Gettext"
             ) == """
             defmodule MyAppWeb.Components.UI.Button do
               use MojaUI.Component
               use Gettext, backend: MyAppWeb.Gettext
               alias MojaUI.ComponentsExtra
               alias MyAppWeb.Components.UI
               # MojaUI.Host.GettextLike stays
               def x, do: Foo.MojaUI.Components.Bar
             end
             """
    end

    test "leaves names alone when an option is missing" do
      assert Registry.rewrite(@source, []) == @source

      assert Registry.rewrite(@source, gettext: "App.Gettext") =~
               "defmodule MojaUI.Components.Button do"
    end
  end

  describe "hash/1" do
    test "is lowercase sha256 hex of the source" do
      assert Registry.hash("abc") ==
               "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
    end

    test "normalises CRLF and CR line endings" do
      assert Registry.hash("a\r\nb\rc\n") == Registry.hash("a\nb\nc\n")
      refute Registry.hash("a\nb") == Registry.hash("a\nb\n")
    end
  end

  test "source_path/1 points inside the package's priv/registry/components" do
    expected = Application.app_dir(:moja_ui, "priv/registry/components/select.ex")
    assert Registry.source_path("select") == expected
    assert Registry.source_path(%{"name" => "select"}) == expected
    assert Registry.source_path(%{"files" => ["components/select.ex"]}) == expected
  end
end
