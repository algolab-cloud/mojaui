defmodule MojaUITest do
  use ExUnit.Case, async: true

  @fixtures Path.expand("fixtures/manifest", __DIR__)
  @manifest Path.expand("../priv/static/moja_ui/manifest.json", __DIR__)

  test "version/0 returns the package version from mix.exs" do
    assert MojaUI.version() == Mix.Project.config()[:version]
    assert MojaUI.version() == "0.1.0-alpha.1"
  end

  describe "sdk_version/0 and compatible_sdk_versions/0" do
    test "match the package's manifest, or nil and [] when it is missing" do
      if File.exists?(@manifest) do
        manifest = JSON.decode!(File.read!(@manifest))
        assert MojaUI.sdk_version() == manifest["sdk_version"]
        assert MojaUI.sdk_version() in MojaUI.compatible_sdk_versions()
      else
        assert MojaUI.sdk_version() == nil
        assert MojaUI.compatible_sdk_versions() == []
      end
    end
  end

  describe "reading a manifest" do
    test "a manifest gives its UI SDK version and the compatible list" do
      assert MojaUI.Manifest.read(Path.join(@fixtures, "current.json")) == %{
               sdk_version: "0.1.0-beta.26",
               compatible: ["0.1.0-beta.26", "0.1.0-beta.25"]
             }
    end

    test "the UI SDK version is compatible even when the list leaves it out" do
      assert MojaUI.Manifest.read(Path.join(@fixtures, "no_compatible.json")) == %{
               sdk_version: "0.1.0-beta.26",
               compatible: ["0.1.0-beta.26"]
             }
    end

    test "a missing manifest gives nil and []" do
      assert MojaUI.Manifest.read(Path.join(@fixtures, "missing.json")) == %{
               sdk_version: nil,
               compatible: []
             }
    end
  end

  describe "default/2" do
    require MojaUI
    @unset MojaUI.default(:moja_ui_test_unset_key, "default")

    test "falls back when the host sets nothing" do
      assert @unset == "default"
    end

    test "expands to Application.compile_env under :defaults" do
      ast = Macro.expand_once(quote(do: MojaUI.default(:size, "default")), __ENV__)

      assert Macro.to_string(ast) ==
               ~s{Application.compile_env(:moja_ui, [:defaults, :size], "default")}
    end
  end
end
