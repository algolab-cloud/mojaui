Code.require_file("../../support/host_fixture.ex", __DIR__)

defmodule Mix.Tasks.MojaUi.ListTest do
  # Not async: the task prints through Mix.shell/0 and changes directory.
  use ExUnit.Case, async: false

  alias Mix.Tasks.MojaUi.Add
  alias Mix.Tasks.MojaUi.List, as: ListTask
  alias MojaUI.HostFixture

  setup do
    shell = Mix.shell()
    Mix.shell(Mix.Shell.Process)
    fixture = HostFixture.setup!()

    on_exit(fn ->
      Mix.shell(shell)
      HostFixture.cleanup!(fixture)
    end)

    fixture
  end

  defp list!(%{root: root, registry: registry}),
    do: HostFixture.run!(root, ListTask, ["--registry", registry])

  defp row(output, name), do: Enum.find(output, &String.starts_with?(&1, name <> " "))

  test "lists every component with class and size before anything is installed", fixture do
    output = list!(fixture)

    assert hd(output) =~ ~r/^Component\s+Class\s+JS \(gz\)\s+Installed\s+State$/
    assert row(output, "icon") =~ ~r/^icon\s+A\s+-\s+-$/
    assert row(output, "kbd") =~ ~r/^kbd\s+A\s+-\s+-$/
    assert row(output, "select") =~ ~r/^select\s+C\s+87\.1 KB\s+-$/
    assert List.last(output) =~ "3 components, 0 installed."
  end

  test "shows the installed version and marks an edited copy", fixture do
    HostFixture.run!(fixture.root, Add, ["--registry", fixture.registry, "select", "--yes"])
    version = MojaUI.version()

    output = list!(fixture)

    assert row(output, "select") =~
             ~r/^select\s+C\s+87\.1 KB\s+#{Regex.escape(version)}\s+installed$/

    assert row(output, "icon") =~ ~r/^icon\s+A\s+-\s+#{Regex.escape(version)}\s+installed$/
    assert row(output, "kbd") =~ ~r/^kbd\s+A\s+-\s+-$/
    assert List.last(output) =~ "3 components, 2 installed."

    path = Path.join(fixture.root, "lib/my_app_web/components/ui/select.ex")
    File.write!(path, File.read!(path) <> "# edited\n")
    assert row(list!(fixture), "select") =~ ~r/installed, edited$/

    File.rm!(path)
    assert row(list!(fixture), "select") =~ ~r/missing$/
  end

  test "leaves out what is documentation only", fixture do
    path = Path.join(fixture.registry, "registry.json")
    registry = path |> File.read!() |> JSON.decode!()
    pattern = %{"name" => "chat", "class" => "a", "docs_only" => true, "files" => []}
    File.write!(path, JSON.encode!(update_in(registry["components"], &[pattern | &1])))

    output = list!(fixture)
    refute row(output, "chat")
    assert List.last(output) =~ "3 components, 0 installed."
  end

  test "lists blocks apart, and counts them", fixture do
    path = Path.join(fixture.registry, "registry.json")
    registry = JSON.decode!(File.read!(path))

    components =
      Enum.map(registry["components"], fn
        %{"name" => "select"} = entry -> Map.put(entry, "block", true)
        entry -> entry
      end)

    File.write!(path, JSON.encode!(%{registry | "components" => components}))

    HostFixture.run!(fixture.root, Add, ["--registry", fixture.registry, "select", "--yes"])
    output = list!(fixture)

    heading = Enum.find_index(output, &(&1 =~ ~r/^\s*Blocks:/))
    assert heading
    assert Enum.find_index(output, &String.starts_with?(&1, "select ")) > heading
    assert Enum.find_index(output, &String.starts_with?(&1, "kbd ")) < heading
    assert row(output, "select") =~ ~r/installed$/
    assert List.last(output) =~ "2 components and 1 blocks, 2 installed."
  end
end
