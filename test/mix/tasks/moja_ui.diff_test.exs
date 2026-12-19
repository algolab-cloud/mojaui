Code.require_file("../../support/host_fixture.ex", __DIR__)

defmodule Mix.Tasks.MojaUi.DiffTest do
  # Not async: the tasks print through Mix.shell/0 and change directory.
  use ExUnit.Case, async: false

  alias Mix.Tasks.MojaUi.{Add, Diff, Update}
  alias MojaUI.HostFixture

  @ui "lib/my_app_web/components/ui"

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

  defp add!(%{root: root, registry: registry}, args),
    do: HostFixture.run!(root, Add, ["--registry", registry | args])

  defp diff!(%{root: root, registry: registry}, args),
    do: root |> HostFixture.run!(Diff, ["--registry", registry | args]) |> Enum.join("\n")

  defp update!(%{root: root, registry: registry}, args),
    do: HostFixture.run!(root, Update, ["--registry", registry | args])

  # Runs a task that is expected to exit, and returns `{exit_reason, output}`.
  defp diff_exit(%{root: root, registry: registry}, args) do
    flush()
    reason = File.cd!(root, fn -> catch_exit(Diff.run(["--registry", registry | args])) end)
    {reason, collect() |> Enum.join("\n")}
  end

  defp flush do
    receive do
      {:mix_shell, _, _} -> flush()
    after
      0 -> :ok
    end
  end

  defp collect do
    receive do
      {:mix_shell, kind, [message]} when kind in [:info, :error] ->
        [IO.iodata_to_binary(message) | collect()]

      {:mix_shell, _, _} ->
        collect()
    after
      0 -> []
    end
  end

  # Changes a component's source in the registry, as a new release would.
  defp change_registry!(%{registry: registry}, name, from, to) do
    path = Path.join(registry, "components/#{name}.ex")
    source = File.read!(path)
    assert source =~ from
    File.write!(path, String.replace(source, from, to))
  end

  defp edit_copy!(%{root: root}, name, suffix) do
    path = Path.join(root, "#{@ui}/#{name}.ex")
    File.write!(path, File.read!(path) <> suffix)
  end

  test "a fresh install is up to date, and --exit-code stays quiet", fixture do
    add!(fixture, ["select", "kbd", "--yes"])

    text = diff!(fixture, ["--exit-code"])

    for name <- ~w(icon kbd select), do: assert(text =~ "* #{name}: up to date")
    assert text =~ "3 up to date"
    refute text =~ "@@"
  end

  test "a changed registry source is reported with a unified diff", fixture do
    add!(fixture, ["kbd"])
    change_registry!(fixture, "kbd", "rounded-sm border px-1", "rounded-md border px-2")

    text = diff!(fixture, [])

    assert text =~ "* kbd: registry changed\n"
    refute text =~ "edited here"
    assert text =~ "--- a/#{@ui}/kbd.ex (your copy)"
    assert text =~ "+++ b/#{@ui}/kbd.ex (registry, rewritten)"
    assert text =~ ~r/^\s+@@ -\d+(,\d+)? \+\d+(,\d+)? @@$/m
    assert text =~ ~s(-    <kbd class="rounded-sm border px-1 font-mono text-xs">)
    assert text =~ ~s(+    <kbd class="rounded-md border px-2 font-mono text-xs">)
    assert text =~ "1 registry changed"
  end

  test "the registry side of the diff is rewritten into the host's namespace", fixture do
    add!(fixture, ["kbd"])
    change_registry!(fixture, "kbd", "A keyboard key.", "A key on the keyboard.")

    text = diff!(fixture, [])

    assert text =~ "+  @moduledoc \"A key on the keyboard.\""
    assert text =~ "defmodule MyAppWeb.Components.UI.Kbd do"
    refute text =~ "MojaUI.Components"
  end

  test "an edited copy is reported, and the diff shows the edit", fixture do
    add!(fixture, ["kbd"])
    edit_copy!(fixture, "kbd", "# the host's change\n")

    text = diff!(fixture, [])

    assert text =~ "* kbd: edited here\n"
    refute text =~ "registry changed"
    assert text =~ "-# the host's change"
    assert text =~ "1 edited here"
  end

  test "an edited copy of a changed registry source is both", fixture do
    add!(fixture, ["kbd"])
    edit_copy!(fixture, "kbd", "# the host's change\n")
    change_registry!(fixture, "kbd", "A keyboard key.", "A key on the keyboard.")

    text = diff!(fixture, [])

    assert text =~ "* kbd: registry changed and edited here\n"
    assert text =~ "-# the host's change"
    assert text =~ "+  @moduledoc \"A key on the keyboard.\""
  end

  test "--exit-code exits 1 after an edit, and 0 after update of an unedited copy", fixture do
    add!(fixture, ["kbd", "icon"])
    assert diff!(fixture, ["--exit-code"]) =~ "2 up to date"

    # An edit: exit 1.
    edit_copy!(fixture, "icon", "# mine\n")
    assert {{:shutdown, 1}, output} = diff_exit(fixture, ["--exit-code"])
    assert output =~ "* icon: edited here"
    assert output =~ "* kbd: up to date"

    # Without the flag the same state exits normally.
    assert diff!(fixture, []) =~ "edited here"

    # A registry change in an unedited copy: exit 1, and 0 once update has run.
    change_registry!(fixture, "kbd", "A keyboard key.", "A key on the keyboard.")
    assert {{:shutdown, 1}, _} = diff_exit(fixture, ["--exit-code", "kbd"])

    update!(fixture, ["kbd"])
    assert diff!(fixture, ["--exit-code", "kbd"]) =~ "* kbd: up to date"
  end

  test "a name limits the report; an unknown name is an error", fixture do
    add!(fixture, ["kbd", "icon"])
    change_registry!(fixture, "kbd", "A keyboard key.", "A key on the keyboard.")

    text = diff!(fixture, ["icon"])
    assert text =~ "* icon: up to date"
    refute text =~ "kbd"

    assert_raise Mix.Error, ~r/select is not installed/, fn ->
      HostFixture.run!(fixture.root, Diff, ["--registry", fixture.registry, "select"])
    end
  end

  test "a deleted copy is reported as missing", fixture do
    add!(fixture, ["kbd"])
    File.rm!(Path.join(fixture.root, "#{@ui}/kbd.ex"))

    text = diff!(fixture, [])

    assert text =~ "* kbd: missing here"
    assert text =~ "#{@ui}/kbd.ex is gone"
    assert {{:shutdown, 1}, _} = diff_exit(fixture, ["--exit-code"])
  end

  test "a component the registry no longer has is reported", fixture do
    add!(fixture, ["kbd"])
    registry_json = Path.join(fixture.registry, "registry.json")
    registry = registry_json |> File.read!() |> JSON.decode!()

    File.write!(
      registry_json,
      JSON.encode!(%{
        "components" => Enum.reject(registry["components"], &(&1["name"] == "kbd"))
      })
    )

    assert diff!(fixture, []) =~ "* kbd: not in this registry"
  end

  test "diff writes nothing", fixture do
    add!(fixture, ["kbd"])
    edit_copy!(fixture, "kbd", "# mine\n")
    change_registry!(fixture, "kbd", "A keyboard key.", "A key on the keyboard.")
    before = HostFixture.snapshot(fixture.root)

    diff!(fixture, [])

    assert HostFixture.snapshot(fixture.root) == before
  end

  test "without moja_ui.json there is nothing to compare", fixture do
    assert_raise Mix.Error, ~r/no moja_ui.json here/, fn ->
      HostFixture.run!(fixture.root, Diff, ["--registry", fixture.registry])
    end
  end

  describe "unified/4" do
    test "equal texts give no lines" do
      assert Diff.unified("a\nb\n", "a\nb\n", "old", "new") == []
      assert Diff.unified("a\r\nb\r\n", "a\nb\n", "old", "new") == []
    end

    test "one changed line, with its context" do
      old = "1\n2\n3\n4\n5\n6\n7\n8\n9\n"
      new = "1\n2\n3\n4\nfive\n6\n7\n8\n9\n"

      assert Diff.unified(old, new, "old", "new") == [
               "--- old",
               "+++ new",
               "@@ -2,7 +2,7 @@",
               " 2",
               " 3",
               " 4",
               "-5",
               "+five",
               " 6",
               " 7",
               " 8"
             ]
    end

    test "two distant changes are two hunks; two near ones are one" do
      old = Enum.map_join(1..20, "\n", &"l#{&1}") <> "\n"

      far = old |> String.replace("l2\n", "L2\n") |> String.replace("l19\n", "L19\n")
      lines = Diff.unified(old, far, "old", "new")
      assert Enum.count(lines, &String.starts_with?(&1, "@@")) == 2

      near = old |> String.replace("l8\n", "L8\n") |> String.replace("l12\n", "L12\n")
      lines = Diff.unified(old, near, "old", "new")
      assert Enum.count(lines, &String.starts_with?(&1, "@@")) == 1
      assert "@@ -5,11 +5,11 @@" in lines
    end

    test "an added or removed block, and one-line files" do
      assert Diff.unified("a\n", "a\nb\nc\n", "old", "new") ==
               ["--- old", "+++ new", "@@ -1 +1,3 @@", " a", "+b", "+c"]

      assert Diff.unified("a\nb\n", "", "old", "new") ==
               ["--- old", "+++ new", "@@ -1,2 +0,0 @@", "-a", "-b"]
    end

    test "a difference only in the final newline is still reported" do
      assert Diff.unified("a\n", "a", "old", "new") ==
               [
                 "--- old",
                 "+++ new",
                 "(the files differ only at the end: the final newline)"
               ]
    end
  end
end
