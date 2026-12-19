defmodule MojaUI.HostFixture do
  @moduledoc """
  A throw-away host app and a small registry for the installer task tests.

  `setup!/0` copies `test/fixtures/host_app` (a tree shaped like
  `mix phx.new my_app`) into a fresh directory under `System.tmp_dir!()`, and
  writes beside it a registry with three components:

    * `icon`: class A
    * `select`: class C, depends on `icon`, widget `select`, Kiswahili text
    * `kbd`: class A, no text

  Load it from a test file with `Code.require_file/2`: `test/support` is not in
  the package's `elixirc_paths`.
  """

  @host_app Path.expand("../fixtures/host_app", __DIR__)

  @sources %{
    "icon" => """
    defmodule MojaUI.Components.Icon do
      @moduledoc "An icon from the Lucide set."
      use Phoenix.Component

      attr :name, :string, required: true
      attr :class, :any, default: nil

      def icon(assigns) do
        ~H\"""
        <span class={[@name, @class]} aria-hidden="true"></span>
        \"""
      end
    end
    """,
    "select" => """
    defmodule MojaUI.Components.Select do
      @moduledoc "A list of options opened from a button."
      use Phoenix.Component
      use Gettext, backend: MojaUI.Host.Gettext

      import MojaUI.Components.Icon

      attr :id, :string, required: true
      attr :count, :integer, default: 0

      def select(assigns) do
        assigns =
          assigns
          |> assign(:placeholder, dgettext("moja_ui", "Select an option"))
          |> assign(:selected, dngettext("moja_ui", "%{count} selected", "%{count} selected", assigns.count))

        ~H\"""
        <button id={@id}>{@placeholder} <.icon name="chevron-down" /></button>
        \"""
      end
    end
    """,
    "kbd" => """
    defmodule MojaUI.Components.Kbd do
      @moduledoc "A keyboard key."
      use Phoenix.Component

      slot :inner_block, required: true

      def kbd(assigns) do
        ~H\"""
        <kbd class="rounded-sm border px-1 font-mono text-xs">{render_slot(@inner_block)}</kbd>
        \"""
      end
    end
    """
  }

  @pot """
  msgid ""
  msgstr ""
  "Content-Type: text/plain; charset=UTF-8\\n"

  msgid "%{count} selected"
  msgid_plural "%{count} selected"
  msgstr[0] ""
  msgstr[1] ""

  msgid "Select an option"
  msgstr ""
  """

  @en """
  msgid ""
  msgstr ""
  "Content-Type: text/plain; charset=UTF-8\\n"
  "Language: en\\n"
  "Plural-Forms: nplurals=2; plural=(n != 1);\\n"

  msgid "%{count} selected"
  msgid_plural "%{count} selected"
  msgstr[0] ""
  msgstr[1] ""

  msgid "Select an option"
  msgstr ""
  """

  @sw """
  msgid ""
  msgstr ""
  "Content-Type: text/plain; charset=UTF-8\\n"
  "Language: sw\\n"
  "Plural-Forms: nplurals=2; plural=(n != 1);\\n"

  msgid "%{count} selected"
  msgid_plural "%{count} selected"
  msgstr[0] "%{count} kimechaguliwa"
  msgstr[1] "%{count} vimechaguliwa"

  msgid "Select an option"
  msgstr "Chagua chaguo"
  """

  @doc """
  Creates a fresh host and registry. Returns `%{root: host_dir, registry: dir}`;
  pass `registry` to the tasks as `--registry`.
  """
  def setup! do
    base = Path.join(System.tmp_dir!(), "moja_ui_host_#{System.unique_integer([:positive])}")
    root = Path.join(base, "my_app")
    registry = Path.join(base, "registry")

    File.mkdir_p!(base)
    File.cp_r!(@host_app, root)
    write_registry!(registry)

    %{root: root, registry: registry, base: base}
  end

  @doc "Deletes what `setup!/0` made."
  def cleanup!(%{base: base}), do: File.rm_rf!(base)

  @doc """
  Runs a Mix task module in `root` with `args`, returning what it printed
  (info and error lines, in order). Raises what the task raises.
  """
  def run!(root, task, args) do
    flush()
    File.cd!(root, fn -> task.run(args) end)
    output()
  end

  @doc "Like `run!/3`, but returns `{:raised, message, output}` when the task raises."
  def run(root, task, args) do
    flush()

    try do
      File.cd!(root, fn -> task.run(args) end)
      {:ok, output()}
    rescue
      error in Mix.Error -> {:raised, Exception.message(error), output()}
    end
  end

  @doc "Every regular file under `root` with its sha256, sorted by path."
  def snapshot(root) do
    for path <- Path.wildcard(Path.join(root, "**/*"), match_dot: true),
        File.regular?(path),
        do: {Path.relative_to(path, root), :crypto.hash(:sha256, File.read!(path))}
  end

  @doc "Reads a file of the host."
  def read!(root, rel), do: File.read!(Path.join(root, rel))

  defp write_registry!(dir) do
    components =
      for {name, class, deps, js, kb, msgids} <- [
            {"icon", "a", [], [], nil, []},
            {"kbd", "a", [], [], nil, []},
            {"select", "c", ["icon"], ["select"], 87.1, ["%{count} selected", "Select an option"]}
          ] do
        source = Map.fetch!(@sources, name)
        File.mkdir_p!(Path.join(dir, "components"))
        File.write!(Path.join(dir, "components/#{name}.ex"), source)

        %{
          "name" => name,
          "class" => class,
          "description" => "Fixture #{name}.",
          "files" => ["components/#{name}.ex"],
          "depends_on" => deps,
          "js" => js,
          "js_gz_kb" => kb,
          "sdk_strategy" => if(class == "c", do: "ignore"),
          "examples" => [],
          "gettext" => msgids,
          "since" => "0.1.0",
          "changed_in" => [],
          "sha256" => MojaUI.Registry.hash(source)
        }
      end

    File.write!(Path.join(dir, "registry.json"), JSON.encode!(%{"components" => components}))

    for {rel, body} <- [
          {"gettext/moja_ui.pot", @pot},
          {"gettext/en/LC_MESSAGES/moja_ui.po", @en},
          {"gettext/sw/LC_MESSAGES/moja_ui.po", @sw}
        ] do
      path = Path.join(dir, rel)
      File.mkdir_p!(Path.dirname(path))
      File.write!(path, body)
    end
  end

  defp flush do
    receive do
      {:mix_shell, _, _} -> flush()
    after
      0 -> :ok
    end
  end

  defp output do
    receive do
      {:mix_shell, kind, [message]} when kind in [:info, :error] ->
        [IO.iodata_to_binary(message) | output()]

      {:mix_shell, _, _} ->
        output()
    after
      0 -> []
    end
  end
end
