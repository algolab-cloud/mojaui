defmodule Mix.Tasks.MojaUi.Docs.Export do
  @shortdoc "Writes the whole site as files, for a server without Elixir"
  @moduledoc """
  Writes MojaUI's whole site as files, for GitHub Pages or any other server of files.

      mix moja_ui.docs.export --out DIR --base /mojaui --url https://example.com/mojaui

    * `--out` is the folder. What is in it is replaced.
    * `--base` is the path under which the site stands (`/` for a domain of its own).
    * `--url` is the site's full address, for search engines and link previews.

    * `--only TEXT` writes the pages whose path begins with it and follows no link, to try
      something out: `--only /components/button`.

  Nothing on the static site is written by hand: `docs/decisions/P1-01-static-site.md` says
  how it works. The task stops, and names the page or the line, at a dead link and at code
  that no browser can run.
  """
  use Mix.Task

  @impl true
  def run(args) do
    {opts, _} =
      OptionParser.parse!(args,
        strict: [out: :string, base: :string, url: :string, only: :string]
      )

    out = Path.expand(opts[:out] || Mix.raise("--out DIR is missing"))
    base = "/" <> String.trim(opts[:base] || "/", "/")
    base = if base == "/", do: "", else: base
    url = URI.parse(opts[:url] || Mix.raise("--url https://… is missing"))

    if Mix.env() == :prod, do: export(out, base, url, opts[:only]), else: again(args)
  end

  # The pages are those of a release: no reloader, no notes for developers in the HTML.
  defp again(args) do
    key = System.get_env("SECRET_KEY_BASE") || Base.encode64(:crypto.strong_rand_bytes(48))

    {_, status} =
      System.cmd("mix", ["moja_ui.docs.export" | args],
        env: [{"MIX_ENV", "prod"}, {"SECRET_KEY_BASE", key}],
        into: IO.stream()
      )

    if status != 0, do: exit({:shutdown, status})
  end

  defp export(out, base, url, only) do
    Mix.Task.run("app.config")
    endpoint = Application.fetch_env!(:moja_ui_docs, MojaUIDocsWeb.Endpoint)

    Application.put_env(
      :moja_ui_docs,
      MojaUIDocsWeb.Endpoint,
      Keyword.merge(endpoint,
        server: false,
        cache_static_manifest: nil,
        url: [scheme: url.scheme, host: url.host, port: url.port]
      )
    )

    Logger.configure(level: :warning)
    {:ok, _} = Application.ensure_all_started(:moja_ui_docs)
    clear(out)

    work = Path.join(Mix.Project.build_path(), "static_site")

    case MojaUIDocs.Static.Export.run(out, base, MojaUIDocsWeb.Endpoint.url(), work, only) do
      {:ok, done} ->
        Mix.shell().info("#{done.pages} pages and #{done.scripts} scripts in #{out}")

      {:error, faults} ->
        for fault <- Enum.take(faults, 40), do: Mix.shell().error("  " <> fault)
        Mix.raise("The site was not exported: #{length(faults)} faults.")
    end
  end

  # Only a folder that an export has written is emptied.
  defp clear(out) do
    cond do
      not File.exists?(out) or File.ls!(out) == [] -> :ok
      File.exists?(Path.join(out, ".nojekyll")) -> File.rm_rf!(out)
      true -> Mix.raise("#{out} holds other files. Choose an empty folder.")
    end
  end
end
