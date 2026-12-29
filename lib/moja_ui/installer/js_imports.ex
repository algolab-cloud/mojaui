defmodule MojaUI.Installer.JsImports do
  @moduledoc """
  Builds `assets/js/moja_ui.js`: one `import "moja_ui/<widget>"` line per
  installed UI SDK widget.

  esbuild finds the `moja_ui` package through `NODE_PATH` (the host's `deps/`)
  and resolves the subpath through the `exports` map of its `package.json`
  (decision M0-02). The host's `app.js` imports this file once, with
  `import "./moja_ui"`.

  The installer keeps the widget lines sorted and unique and leaves every other
  line of the file as the host has it.
  """

  @file_path "assets/js/moja_ui.js"
  @header "// UI SDK widgets used by mojaui components. Managed by mix moja_ui.add.\n"

  @doc "The relative path of the imports file."
  @spec file() :: Path.t()
  def file, do: @file_path

  @doc """
  Returns the new content of `moja_ui.js` importing `widgets`, given the current
  content (`nil` when the file does not exist). Existing widget imports are kept.
  """
  @spec update(String.t() | nil, [String.t()]) :: String.t()
  def update(nil, widgets), do: @header <> lines(widgets)

  def update(content, widgets) do
    re = ~r/^\s*import\s+["']moja_ui\/([\w-]+)["'];?\s*$/
    lines = String.split(content, "\n")

    found =
      for line <- lines, match = Regex.run(re, line), do: Enum.at(match, 1)

    others = Enum.reject(lines, &(&1 =~ re))
    others = others |> Enum.reverse() |> Enum.drop_while(&(&1 == "")) |> Enum.reverse()
    body = Enum.join(others, "\n")
    body = if body == "", do: "", else: body <> "\n"

    body <> lines(found ++ widgets)
  end

  defp lines(widgets) do
    widgets |> Enum.uniq() |> Enum.sort() |> Enum.map_join(&~s(import "moja_ui/#{&1}"\n))
  end
end
