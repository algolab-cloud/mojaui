defmodule MojaUI.ComponentTest do
  # Not async: these tests compile modules and change the :moja_ui app env.
  use ExUnit.Case, async: false

  import ExUnit.CaptureIO
  require Phoenix.LiveViewTest

  @fixtures Path.expand("../fixtures/manifest", __DIR__)

  setup_all do
    case GenServer.start(TwMerge.Cache, [], name: :moja_ui_test_tw_merge_cache) do
      {:ok, _pid} -> :ok
      {:error, {:already_started, pid}} -> :sys.get_state(pid)
    end

    :ok
  end

  setup do
    on_exit(fn -> Application.delete_env(:moja_ui, :defaults) end)
    :ok
  end

  # Compiles `source`, returns the stderr output and the modules it defined,
  # and unloads them afterwards.
  defp compile(source) do
    parent = self()

    stderr =
      capture_io(:stderr, fn ->
        modules = Code.compile_string(source, "nofile")
        send(parent, {:modules, Enum.map(modules, &elem(&1, 0))})
      end)

    assert_received {:modules, modules}

    on_exit(fn ->
      for module <- modules do
        :code.purge(module)
        :code.delete(module)
      end
    end)

    {stderr, modules}
  end

  defp unique(name), do: "MojaUI.ComponentTest.#{name}#{System.unique_integer([:positive])}"

  describe "use MojaUI.Component" do
    test "brings in Phoenix.Component, cn/1, variants/2, the JS alias and MojaUI.default/2" do
      mod = unique("Hint")

      {stderr, _} =
        compile("""
        defmodule #{mod} do
          use MojaUI.Component

          @moja_ui_name "hint"
          @default_size MojaUI.default(:size, "default")

          @styles [
            base: "inline-flex rounded-md",
            variants: [size: %{"default" => "h-9", "sm" => "h-8"}],
            defaults: [size: @default_size]
          ]

          attr :size, :string, default: @default_size
          attr :class, :any, default: nil
          attr :rest, :global

          def hint(assigns) do
            assigns = assign(assigns, :classes, variants(@styles, assigns))

            ~H\"""
            <span class={cn([@classes, @class])} phx-click={JS.toggle(to: "#x")} {@rest}>hi</span>
            \"""
          end

          def default_size, do: @default_size
        end
        """)

      assert stderr == ""
      module = Module.concat([mod])
      assert module.default_size() == "default"

      html =
        Phoenix.LiveViewTest.render_component(&module.hint/1, size: "sm", class: "h-7 mt-2")

      assert html =~ ~s(class="inline-flex rounded-md h-7 mt-2")
      assert html =~ "phx-click="
    end

    test "default/2 reads config :moja_ui, defaults: [size: ...] at compile time" do
      source = fn mod ->
        """
        defmodule #{mod} do
          use MojaUI.Component
          @default_size MojaUI.default(:size, "default")
          def default_size, do: @default_size
        end
        """
      end

      without = unique("Plain")
      compile(source.(without))
      assert Module.concat([without]).default_size() == "default"

      Application.put_env(:moja_ui, :defaults, size: "sm")
      with_config = unique("Small")
      compile(source.(with_config))
      assert Module.concat([with_config]).default_size() == "sm"

      # The first module keeps the value it was compiled with.
      assert Module.concat([without]).default_size() == "default"
    end
  end

  describe "the sdk: stamp" do
    defp stamped(mod, sdk, manifest, name \\ ~s(@moja_ui_name "select")) do
      """
      defmodule #{mod} do
        use MojaUI.Component, sdk: #{inspect(sdk)}, manifest: #{inspect(manifest)}
        #{name}
      end
      """
    end

    test "warns once for a version the manifest does not list" do
      mod = unique("Select")
      manifest = Path.join(@fixtures, "current.json")

      {stderr, _} = compile(stamped(mod, "0.1.0-beta.20", manifest))

      assert stderr =~ "#{mod} was copied for UI SDK 0.1.0-beta.20"
      assert stderr =~ "carries UI SDK 0.1.0-beta.26"
      assert stderr =~ "mix moja_ui.update select"
      assert length(String.split(stderr, "was copied for UI SDK")) == 2
    end

    test "no warning for the manifest's version or a compatible one" do
      manifest = Path.join(@fixtures, "current.json")

      assert {"", _} = compile(stamped(unique("Current"), "0.1.0-beta.26", manifest))
      assert {"", _} = compile(stamped(unique("Compatible"), "0.1.0-beta.25", manifest))
    end

    test "no warning when there is no manifest" do
      manifest = Path.join(@fixtures, "missing.json")
      assert {"", _} = compile(stamped(unique("NoManifest"), "0.1.0-beta.1", manifest))
    end

    test "no warning without sdk:" do
      assert {"", _} = compile("defmodule #{unique("ClassA")} do use MojaUI.Component end")
    end

    test "without @moja_ui_name the command names the module" do
      mod = unique("DropdownMenu")
      manifest = Path.join(@fixtures, "current.json")

      {stderr, _} = compile(stamped(mod, "0.1.0-beta.20", manifest, ""))

      assert stderr =~ ~r/mix moja_ui\.update dropdown_menu\d+/
    end

    test "sdk: must be a string" do
      assert_raise ArgumentError, ~r/sdk: to be a version string/, fn ->
        compile("defmodule #{unique("Bad")} do use MojaUI.Component, sdk: 25 end")
      end
    end

    test "without manifest:, the package's own manifest is used" do
      mod = unique("Package")

      {stderr, _} =
        compile("""
        defmodule #{mod} do
          use MojaUI.Component, sdk: "0.0.0-never"
          @moja_ui_name "select"
        end
        """)

      # Decided by the package's manifest file, which may not be built yet.
      if File.exists?(Path.expand("../../priv/static/moja_ui/manifest.json", __DIR__)) do
        assert stderr =~ "mix moja_ui.update select"
      else
        assert stderr == ""
      end
    end
  end
end
