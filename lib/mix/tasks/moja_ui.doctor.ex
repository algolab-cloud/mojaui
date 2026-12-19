defmodule Mix.Tasks.MojaUi.Doctor do
  @shortdoc "Checks the installed MojaUI components, imports, tokens and translations"

  @moduledoc """
  Checks that what `mix moja_ui.add` installed still fits together.

      mix moja_ui.doctor

  It checks, and prints one section for each:

    * **Copies**: every file `moja_ui.json` records exists
    * **UI SDK stamps**: each class C copy's `use MojaUI.Component, sdk: "…"`
      matches the UI SDK build the installed `moja_ui` carries (or one on its
      compatible list); a mismatch is fixed by `mix moja_ui.update <name>`
    * **JavaScript imports**: `assets/js/moja_ui.js` has a line for every
      widget an installed component needs, and none for a widget nobody needs
    * **Theme tokens**: `assets/css/moja_ui.css` defines every custom property
      of the registry theme; you may change values, never names
    * **Translations**: each msgid of the installed components is in
      `moja_ui.po` of every locale under `priv/gettext/`; an empty `msgstr` is
      listed as "to translate"

  It ends with the browser floor. It exits with status 1 when it found an
  error, and with 0 when there are only warnings. It writes nothing.
  """

  use Mix.Task

  alias Mix.Tasks.MojaUi.Diff
  alias MojaUI.Installer.{Doctor, Manifest}

  @switches [registry: :string, sdk_manifest: :string]

  @impl Mix.Task
  def run(argv) do
    {opts, []} = OptionParser.parse!(argv, strict: @switches)
    ctx = Diff.load!("moja_ui.doctor", opts)

    sdk =
      case opts[:sdk_manifest] do
        nil -> %{sdk_version: MojaUI.sdk_version(), compatible: MojaUI.compatible_sdk_versions()}
        path -> MojaUI.Manifest.read(path)
      end

    sections =
      Doctor.run(
        root: ctx.project.root,
        manifest: ctx.manifest,
        registry: ctx.registry,
        registry_dir: ctx.registry_dir,
        sdk: sdk,
        app_js: ctx.project.app_js
      )

    installed = Manifest.installed(ctx.manifest)

    Mix.shell().info(
      "moja_ui #{MojaUI.version()}, UI SDK #{sdk.sdk_version || "none"}; " <>
        "installed: #{if installed == [], do: "nothing", else: Enum.join(installed, ", ")}\n"
    )

    Enum.each(sections, &print_section/1)

    Mix.shell().info("\nBrowser floor: #{Doctor.browser_floor()}.")

    {errors, warnings} = Doctor.counts(sections)
    Mix.shell().info("#{plural(errors, "error")}, #{plural(warnings, "warning")}")

    if errors > 0, do: exit({:shutdown, 1}), else: :ok
  end

  defp print_section(%{title: title, findings: []}) do
    Mix.shell().info("#{title}: ok")
  end

  defp print_section(%{title: title, findings: findings}) do
    Mix.shell().info("#{title}:")

    for %{level: level, message: message} <- findings do
      case level do
        :error -> Mix.shell().info([:red, "  error: ", :reset, message])
        :warning -> Mix.shell().info([:yellow, "  warning: ", :reset, message])
      end
    end
  end

  defp plural(1, word), do: "1 #{word}"
  defp plural(n, word), do: "#{n} #{word}s"
end
