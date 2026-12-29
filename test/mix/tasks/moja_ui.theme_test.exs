Code.require_file("../../support/host_fixture.ex", __DIR__)

defmodule Mix.Tasks.MojaUi.ThemeTest do
  # Not async: the task prints through Mix.shell/0 and changes directory.
  use ExUnit.Case, async: false

  alias Mix.Tasks.MojaUi.Init
  alias Mix.Tasks.MojaUi.Theme, as: Task
  alias MojaUI.{HostFixture, Theme}
  alias MojaUI.Theme.Stylesheet

  @file_name "assets/css/moja_ui.css"
  @teal %Theme{accent: "teal", base: "stone", radius: "large", menu: "inverted"}
  @rose %Theme{accent: "rose", style: "compact"}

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

  defp init!(%{root: root, registry: registry}, args \\ []),
    do: HostFixture.run!(root, Init, ["--registry", registry, "--yes" | args])

  defp theme!(%{root: root}, args), do: HostFixture.run!(root, Task, args)
  defp theme(%{root: root}, args), do: HostFixture.run(root, Task, args)
  defp css(%{root: root}), do: HostFixture.read!(root, @file_name)
  defp manifest(%{root: root}), do: root |> HostFixture.read!("moja_ui.json") |> JSON.decode!()

  defp edit!(%{root: root} = fixture, from, to) do
    css = css(fixture)
    assert css =~ from
    File.write!(Path.join(root, @file_name), String.replace(css, from, to, global: false))
  end

  defp has!(css, theme) do
    {:ok, values} = Stylesheet.read(css)
    assert values == Stylesheet.values(theme)
  end

  test "init --preset writes the theme and records it", fixture do
    code = Theme.encode(@teal)
    init!(fixture, ["--preset", code])

    has!(css(fixture), @teal)
    assert css(fixture) =~ "mojaui theme."
    assert manifest(fixture)["theme"] == code
  end

  test "init --preset on an app that has a theme file names the other task", fixture do
    init!(fixture)
    before = HostFixture.snapshot(fixture.root)

    assert {:raised, message, _} =
             HostFixture.run(fixture.root, Init, [
               "--registry",
               fixture.registry,
               "--yes",
               "--preset",
               Theme.encode(@teal)
             ])

    assert message =~ "mix moja_ui.theme #{Theme.encode(@teal)}"
    assert HostFixture.snapshot(fixture.root) == before
  end

  test "a preset changes the values, a second one all of them again, and the default goes back",
       fixture do
    init!(fixture)
    shipped = css(fixture)

    for theme <- [@teal, @rose] do
      theme!(fixture, [Theme.encode(theme), "--yes"])
      has!(css(fixture), theme)
    end

    theme!(fixture, [Theme.encode(%Theme{}), "--yes"])
    assert css(fixture) == shipped
  end

  test "the look that shipped before Calm is nobody's edit", fixture do
    init!(fixture)
    path = Path.join(fixture.root, @file_name)
    {:ok, old, []} = Stylesheet.put(css(fixture), Stylesheet.values(%Theme{style: "standard"}))
    File.write!(path, old)

    output = Enum.join(theme!(fixture, [Theme.encode(%Theme{}), "--yes"]), "\n")

    refute output =~ "You have edited"
    has!(css(fixture), %Theme{})
  end

  test "own edits are shown and kept", fixture do
    init!(fixture)
    theme!(fixture, [Theme.encode(@teal), "--yes"])
    edit!(fixture, "--radius: 0.875rem;", "--radius: 3px;")
    edit!(fixture, "/* Fonts.", "/* My note. Fonts.")

    output = Enum.join(theme!(fixture, [Theme.encode(@rose), "--yes"]), "\n")

    assert output =~ "They are kept"
    assert output =~ "--radius: 3px   preset: 0.5rem"
    refute output =~ "--primary:"
    assert css(fixture) =~ "--radius: 3px;"
    assert css(fixture) =~ "/* My note."
    {:ok, values} = Stylesheet.read(css(fixture))
    assert values.root["primary"] == Stylesheet.values(@rose).root["primary"]
  end

  test "--replace-edits shows them and takes the preset's", fixture do
    init!(fixture)
    edit!(fixture, "--radius: 0.875rem;", "--radius: 3px;")
    output = Enum.join(theme!(fixture, [Theme.encode(@rose), "--yes", "--replace-edits"]), "\n")

    assert output =~ "The preset replaces them"
    assert output =~ "--radius: 3px"
    has!(css(fixture), @rose)
  end

  test "--dry-run and a refused question write nothing", fixture do
    init!(fixture)
    before = HostFixture.snapshot(fixture.root)
    output = Enum.join(theme!(fixture, [Theme.encode(@rose), "--dry-run"]), "\n")
    assert output =~ "values change"

    send(self(), {:mix_shell_input, :yes?, false})

    # `run/3` empties the mailbox first, so answer from inside the task's own process.
    File.cd!(fixture.root, fn ->
      send(self(), {:mix_shell_input, :yes?, false})
      assert_raise Mix.Error, ~r/cancelled/, fn -> Task.run([Theme.encode(@rose)]) end
    end)

    assert HostFixture.snapshot(fixture.root) == before
  end

  test "a file from an older version stays, and a new one lies beside it", fixture do
    init!(fixture)
    edit!(fixture, "  --density: 0.25rem;\n", "")
    edit!(fixture, "--radius: 0.875rem;", "--radius: 3px;")
    old = css(fixture)

    output = Enum.join(theme!(fixture, [Theme.encode(@rose), "--yes"]), "\n")

    assert output =~ "--density"
    assert css(fixture) == old
    new = HostFixture.read!(fixture.root, @file_name <> ".new")
    assert new =~ "--radius: 3px;"
    assert new =~ "--density: 0.225rem;"
    refute Map.has_key?(manifest(fixture), "theme")
  end

  test "a wrong code writes nothing and says what to do", fixture do
    init!(fixture)
    before = HostFixture.snapshot(fixture.root)

    assert {:raised, message, _} = theme(fixture, ["nonsense", "--yes"])
    assert message =~ "is not a preset code"
    assert {:raised, message, _} = theme(fixture, ["c1HvWXNBcL", "--yes"])
    assert message =~ "newer version"
    assert HostFixture.snapshot(fixture.root) == before
  end

  test "a theme with fonts prints how to serve them", fixture do
    init!(fixture)
    code = Theme.encode(%Theme{font: "figtree", heading: "lora"})
    output = Enum.join(theme!(fixture, [code, "--yes"]), "\n")

    assert output =~ "curl -fL -o priv/static/fonts/figtree-latin.woff2"
    assert output =~ ~s(font-family: "Lora";)
    assert output =~ "SIL Open Font License"
  end
end
