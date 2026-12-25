defmodule Mix.Tasks.MojaUi.Registry.BuildTest do
  # Not async: the task writes through Mix.shell/0, which is global.
  use ExUnit.Case, async: false

  alias Mix.Tasks.MojaUi.Registry.Build

  @fixtures Path.expand("../../fixtures/registry", __DIR__)

  # A fresh directory outside the repository for each test (ExUnit's own
  # `:tmp_dir` would write under the project's `tmp/`).
  setup do
    shell = Mix.shell()
    Mix.shell(Mix.Shell.Process)

    tmp_dir =
      Path.join(System.tmp_dir!(), "moja_ui_registry_#{System.unique_integer([:positive])}")

    File.mkdir_p!(tmp_dir)

    on_exit(fn ->
      Mix.shell(shell)
      File.rm_rf!(tmp_dir)
    end)

    %{tmp_dir: tmp_dir}
  end

  defp copy_fixture(name, tmp_dir) do
    root = Path.join(tmp_dir, name)
    File.cp_r!(Path.join(@fixtures, name), root)
    root
  end

  defp run_task(root, args \\ []), do: Build.run(["--root", root | args])

  defp read!(root, path), do: File.read!(Path.join(root, path))

  defp snapshot(root) do
    for path <- Path.wildcard(Path.join(root, "**/*"), match_dot: true),
        File.regular?(path),
        into: %{},
        do: {Path.relative_to(path, root), File.read!(path)}
  end

  describe "a valid tree" do
    setup %{tmp_dir: tmp_dir} do
      root = copy_fixture("ok", tmp_dir)
      run_task(root)
      %{root: root}
    end

    test "writes registry.json sorted by name, with the derived fields", %{root: root} do
      %{"components" => [icon, select]} = JSON.decode!(read!(root, "priv/registry/registry.json"))

      assert icon["name"] == "icon"
      assert icon["js_gz_kb"] == nil
      assert icon["gettext"] == []

      source = read!(root, "priv/registry/components/select.ex")

      assert select == %{
               "name" => "select",
               "class" => "c",
               "description" => "A list of options opened from a button.",
               "files" => ["components/select.ex"],
               "depends_on" => ["icon"],
               "js" => ["select"],
               "js_gz_kb" => 4.2,
               "sdk_strategy" => "ignore",
               "examples" => ["basic"],
               "gettext" => ["%{count} selected", "No \"results\"", "Select an option"],
               "since" => "0.1.0",
               "changed_in" => [],
               "sha256" => MojaUI.Registry.hash(source)
             }

      # The fixture source has CRLF line endings; the hash is of the \n form.
      assert source =~ "\r\n"
      assert select["sha256"] == MojaUI.Registry.hash(String.replace(source, "\r\n", "\n"))
    end

    test "keeps the field order of registry.json fixed", %{root: root} do
      body = read!(root, "priv/registry/registry.json")

      keys =
        Regex.scan(~r/^      "([a-z_0-9]+)":/m, body, capture: :all_but_first)
        |> List.flatten()
        |> Enum.take(13)

      assert keys == ~w(name class description files depends_on js js_gz_kb sdk_strategy
                        examples gettext since changed_in sha256)
    end

    test "merges the gettext parts into the .pot and the .po files", %{root: root} do
      pot = read!(root, "priv/registry/gettext/moja_ui.pot")
      sw = read!(root, "priv/registry/gettext/sw/LC_MESSAGES/moja_ui.po")
      en = read!(root, "priv/registry/gettext/en/LC_MESSAGES/moja_ui.po")

      assert sw =~ ~s("Language: sw\\n")
      assert en =~ ~s("Language: en\\n")
      refute pot =~ "Language:"

      assert sw =~ ~s(msgid "Select an option"\nmsgstr "Chagua"\n)
      assert sw =~ ~s(msgstr[1] "%{count} vimechaguliwa")
      assert pot =~ ~s(msgid "Select an option"\nmsgstr ""\n)
      refute pot =~ "Chagua"

      # Sorted by msgid.
      assert positions(sw, ["%{count} selected", "No \\\"results\\\"", "Select an option"])

      examples_sw = read!(root, "priv/registry/gettext/sw/LC_MESSAGES/examples.po")
      assert examples_sw =~ ~s(msgid "Choose a role"\nmsgstr "Chagua jukumu"\n)
      assert read!(root, "priv/registry/gettext/en/LC_MESSAGES/examples.po") =~ "Choose a role"
    end

    test "merges the contract parts into js/src/sdk-contract.json", %{root: root} do
      assert JSON.decode!(read!(root, "js/src/sdk-contract.json")) == %{
               "widgets" => %{
                 "select" => %{
                   "tags" => %{
                     "ui-select" => %{
                       "attributes" => ["value"],
                       "properties" => ["value", "open"],
                       "events" => ["change"]
                     }
                   }
                 }
               }
             }
    end

    test "is deterministic: a second build gives the same bytes", %{root: root} do
      first = snapshot(root)
      run_task(root)
      assert snapshot(root) == first

      # A fresh copy built once gives the same bytes too.
      again = Path.join(Path.dirname(root), "again")
      File.mkdir_p!(again)
      other = copy_fixture("ok", again)
      run_task(other)
      assert snapshot(other) == first
    end

    test "--check exits 0 when current and 1 when an output would change", %{root: root} do
      before = snapshot(root)
      assert run_task(root, ["--check"]) == :ok
      assert_received {:mix_shell, :info, ["moja_ui.registry.build: generated files are current"]}

      File.write!(Path.join(root, "priv/registry/gettext/sw/LC_MESSAGES/moja_ui.po"), "edited\n")
      assert catch_exit(run_task(root, ["--check"])) == {:shutdown, 1}
      assert_received {:mix_shell, :error, [message]}
      assert message =~ "priv/registry/gettext/sw/LC_MESSAGES/moja_ui.po"

      # --check wrote nothing.
      assert read!(root, "priv/registry/gettext/sw/LC_MESSAGES/moja_ui.po") == "edited\n"

      run_task(root)
      assert snapshot(root) == before
    end

    test "--check exits 1 when a part changes", %{root: root} do
      part = Path.join(root, "priv/registry/components/icon.json")
      File.write!(part, String.replace(File.read!(part), "An SVG icon", "An icon"))
      assert catch_exit(run_task(root, ["--check"])) == {:shutdown, 1}
      assert_received {:mix_shell, :error, [message]}
      assert message =~ "priv/registry/registry.json"
    end
  end

  test "a docs-only part needs no source and has no files or hash", %{tmp_dir: tmp_dir} do
    root = copy_fixture("ok", tmp_dir)

    File.write!(
      Path.join(root, "priv/registry/components/form.json"),
      JSON.encode!(%{
        "name" => "form",
        "class" => "a",
        "docs_only" => true,
        "description" => "Forms guide.",
        "depends_on" => [],
        "js" => [],
        "sdk_strategy" => nil,
        "examples" => ["signup"],
        "since" => "0.1.0",
        "changed_in" => []
      })
    )

    run_task(root)

    %{"components" => components} = JSON.decode!(read!(root, "priv/registry/registry.json"))
    form = Enum.find(components, &(&1["name"] == "form"))

    assert form["docs_only"] == true
    assert form["files"] == []
    assert form["sha256"] == nil
    assert form["gettext"] == []
    assert Enum.find(components, &(&1["name"] == "select"))["sha256"] != nil
  end

  test "a non-boolean docs_only is refused", %{tmp_dir: tmp_dir} do
    root = copy_fixture("ok", tmp_dir)
    part = Path.join(root, "priv/registry/components/icon.json")

    File.write!(
      part,
      String.replace(File.read!(part), ~s("class": "a"), ~s("class": "a", "docs_only": "yes"))
    )

    assert_raise Mix.Error, ~r{"docs_only" must be a boolean}, fn -> run_task(root) end
  end

  test "the group is kept, and only a known one is taken", %{tmp_dir: tmp_dir} do
    root = copy_fixture("ok", tmp_dir)
    part = Path.join(root, "priv/registry/components/icon.json")
    source = File.read!(part)

    File.write!(part, String.replace(source, ~s("class": "a"), ~s("class": "a", "group": "ai")))
    run_task(root)

    %{"components" => components} = JSON.decode!(read!(root, "priv/registry/registry.json"))
    assert Enum.find(components, &(&1["name"] == "icon"))["group"] == "ai"
    refute Map.has_key?(Enum.find(components, &(&1["name"] == "select")), "group")

    File.write!(part, String.replace(source, ~s("class": "a"), ~s("class": "a", "group": "x")))
    assert_raise Mix.Error, ~r{"group" must be "ai"}, fn -> run_task(root) end
  end

  test "a block is built like a component and marked", %{tmp_dir: tmp_dir} do
    root = copy_fixture("ok", tmp_dir)
    part = Path.join(root, "priv/registry/components/icon.json")

    File.write!(
      part,
      String.replace(File.read!(part), ~s("class": "a"), ~s("class": "a", "block": true))
    )

    run_task(root)

    %{"components" => [icon, select]} = JSON.decode!(read!(root, "priv/registry/registry.json"))
    assert icon["block"] == true
    assert icon["files"] == ["components/icon.ex"]
    assert icon["sha256"]
    refute Map.has_key?(select, "block")
  end

  test "a non-boolean block is refused", %{tmp_dir: tmp_dir} do
    root = copy_fixture("ok", tmp_dir)
    part = Path.join(root, "priv/registry/components/icon.json")

    File.write!(
      part,
      String.replace(File.read!(part), ~s("class": "a"), ~s("class": "a", "block": "yes"))
    )

    assert_raise Mix.Error, ~r{"block" must be a boolean}, fn -> run_task(root) end
  end

  test "an empty tree gives an empty registry", %{tmp_dir: tmp_dir} do
    run_task(tmp_dir)

    assert JSON.decode!(read!(tmp_dir, "priv/registry/registry.json")) == %{"components" => []}
    assert read!(tmp_dir, "priv/registry/gettext/sw/LC_MESSAGES/moja_ui.po") =~ "Language: sw"
  end

  test "fails on a dependency cycle", %{tmp_dir: tmp_dir} do
    root = copy_fixture("cycle", tmp_dir)

    assert_raise Mix.Error, ~r/dependency cycle: alpha -> beta -> gamma -> alpha/, fn ->
      run_task(root)
    end

    refute File.exists?(Path.join(root, "priv/registry/registry.json"))
  end

  test "fails on an unknown depends_on name", %{tmp_dir: tmp_dir} do
    root = copy_fixture("unknown_dep", tmp_dir)

    assert_raise Mix.Error, ~r/unknown component "icon" in "depends_on" of select/, fn ->
      run_task(root)
    end
  end

  test "fails, naming the file, when a msgid has no sw entry", %{tmp_dir: tmp_dir} do
    root = copy_fixture("missing_sw", tmp_dir)

    message =
      ~r{priv/registry/components/dialog\.ex: msgid "Open dialog" has no Kiswahili translation in priv/registry/gettext/parts/dialog\.sw\.po}

    assert_raise Mix.Error, message, fn -> run_task(root) end
    refute File.exists?(Path.join(root, "priv/registry/gettext/sw/LC_MESSAGES/moja_ui.po"))
  end

  test "fails when an example msgid has no sw entry", %{tmp_dir: tmp_dir} do
    root = copy_fixture("ok", tmp_dir)
    File.write!(Path.join(root, "priv/registry/gettext/parts/examples/select.sw.po"), "")

    assert_raise Mix.Error, ~r{examples/select/basic\.ex: msgid "Choose a role"}, fn ->
      run_task(root)
    end
  end

  test "fails when two parts translate one msgid differently", %{tmp_dir: tmp_dir} do
    root = copy_fixture("ok", tmp_dir)
    parts = Path.join(root, "priv/registry/gettext/parts")
    File.write!(Path.join(parts, "icon.sw.po"), ~s(msgid "Select an option"\nmsgstr "Teua"\n))

    assert_raise Mix.Error, ~r/"Select an option" is translated differently/, fn ->
      run_task(root)
    end
  end

  test "lists every clash between parts, as after a merge", %{tmp_dir: tmp_dir} do
    root = copy_fixture("ok", tmp_dir)
    parts = Path.join(root, "priv/registry/gettext/parts")

    File.write!(
      Path.join(parts, "icon.sw.po"),
      ~s(msgid "Select an option"\nmsgstr "Teua"\n\nmsgid "No \\"results\\""\nmsgstr "Tupu"\n)
    )

    error = assert_raise Mix.Error, fn -> run_task(root) end
    assert error.message =~ ~s("Select an option" is translated differently)
    assert error.message =~ ~r/"No .*results.*" is translated differently/
  end

  test "fails when a msgid is missing from the en part, which makes the template", %{
    tmp_dir: tmp_dir
  } do
    root = copy_fixture("ok", tmp_dir)
    File.write!(Path.join(root, "priv/registry/gettext/parts/select.en.po"), "")

    assert_raise Mix.Error, ~r{select\.ex: msgid .* is missing from .*parts/select\.en\.po}, fn ->
      run_task(root)
    end
  end

  test "refuses a gettext context, which a host's merge would lose", %{tmp_dir: tmp_dir} do
    root = copy_fixture("ok", tmp_dir)
    source = Path.join(root, "priv/registry/components/icon.ex")

    File.write!(
      source,
      File.read!(source) <> ~s[\n# dpgettext("moja_ui", "one call", "Missed")\n]
    )

    assert_raise Mix.Error, ~r{components/icon\.ex: no gettext contexts}, fn -> run_task(root) end
  end

  test "fails on a part with a bad class or a name that is not its file", %{tmp_dir: tmp_dir} do
    root = copy_fixture("ok", tmp_dir)
    part = Path.join(root, "priv/registry/components/icon.json")
    File.write!(part, String.replace(File.read!(part), ~s("class": "a"), ~s("class": "d")))

    assert_raise Mix.Error, ~r{icon\.json: "class" must be one of a, b, c}, fn ->
      run_task(root)
    end

    File.write!(part, String.replace(File.read!(part), ~s("name": "icon"), ~s("name": "icons")))
    assert_raise Mix.Error, ~r{icon\.json: "name" must be "icon"}, fn -> run_task(root) end
  end

  test "fails when a js widget is missing from the manifest", %{tmp_dir: tmp_dir} do
    root = copy_fixture("ok", tmp_dir)
    File.write!(Path.join(root, "priv/static/moja_ui/manifest.json"), ~s({"widgets": {}}))

    assert_raise Mix.Error, ~r/widget "select" of select is not in/, fn -> run_task(root) end
  end

  test "js_gz_kb is null for every component when the manifest is absent", %{tmp_dir: tmp_dir} do
    root = copy_fixture("ok", tmp_dir)
    File.rm!(Path.join(root, "priv/static/moja_ui/manifest.json"))
    run_task(root)

    %{"components" => components} = JSON.decode!(read!(root, "priv/registry/registry.json"))
    assert Enum.map(components, & &1["js_gz_kb"]) == [nil, nil]
  end

  defp positions(text, needles) do
    indexes = Enum.map(needles, fn needle -> :binary.match(text, needle) |> elem(0) end)
    indexes == Enum.sort(indexes)
  end
end
