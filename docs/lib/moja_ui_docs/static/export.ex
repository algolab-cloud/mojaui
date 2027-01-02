defmodule MojaUIDocs.Static.Export do
  @moduledoc """
  Writes the whole site as files (`mix moja_ui.docs.export`).

  It asks the app's own endpoint for every page, starting from the list of pages and following
  each link, so a page is on the static site because the site links to it, and a link to
  nowhere stops the export. Then it finds out which live components and views each page has,
  has their code compiled for the browser (`MojaUIDocs.Static.Bundle`) and puts the script
  tags into the page.
  """

  alias MojaUIDocs.Static.{Address, Browser, Bundle, Compiler, Page}
  alias MojaUIDocsWeb.{Endpoint, Router, SiteThemeBar}
  alias Phoenix.LiveView.Diff

  @docs Path.expand("../../..", __DIR__)
  # Views that a page brings beside its own.
  @search MojaUIDocsWeb.SearchLive
  # The page of one example is made of parts like any other: `Static.Page` does its ticks.
  @parted [MojaUIDocsWeb.ExampleLive]

  @doc """
  Writes the site to `out`. `base` is the path under which it stands (`"/mojaui"`, or `""`)
  and `origin` its scheme and host. `only` is the beginning of the paths to
  write, or nil for all. Returns `{:ok, summary}` or `{:error, messages}`.
  """
  def run(out, base, origin, work, only \\ nil) do
    site = %{out: out, base: base, origin: origin, work: work, only: only}
    Enum.each([out, work], &File.mkdir_p!/1)
    # GitHub Pages takes the files as they are, and the next export knows the folder as its own.
    put(site, ".nojekyll", "")

    with {:ok, pages} <- step("pages", fn -> pages(site) end),
         {:ok, assets} <- step("assets", fn -> assets(site) end),
         {:ok, scripts} <- step("scripts", fn -> scripts(site, pages) end),
         :ok <- step("files", fn -> write(site, pages, assets, scripts) end) do
      {:ok, %{pages: length(pages), scripts: map_size(scripts.sets) + 1}}
    end
  end

  defp step(name, work) do
    from = System.monotonic_time(:millisecond)
    result = work.()
    IO.puts("  #{name}: #{System.monotonic_time(:millisecond) - from} ms")
    result
  end

  defp side_by_side(list, fun, workers \\ max(2, System.schedulers_online() - 2)) do
    list
    |> Task.async_stream(fun, timeout: :infinity, ordered: false, max_concurrency: workers)
    |> Enum.map(fn {:ok, result} -> result end)
  end

  # --- the pages ------------------------------------------------------------------------

  # Every page is `{path of the app with its query, language}`; the key is its file.
  defp pages(site) do
    listen()

    from =
      for locale <- Address.locales(),
          path <- seeds(),
          String.starts_with?(path, site.only || ""),
          do: {path, locale, "the list of pages"}

    {pages, faults} = crawl(site, from, %{}, [])
    pages = Map.values(pages)

    case Enum.reverse(faults) ++ anchors(pages) do
      [] -> {:ok, pages}
      faults -> {:error, faults}
    end
  after
    :telemetry.detach(__MODULE__)
  end

  defp seeds do
    examples =
      for {component, example} <- MojaUIDocs.Examples.names(),
          do: "/examples/#{component}/#{example}"

    previews = for s <- MojaUIDocsWeb.ThemePreviewLive.scenes(), do: "/theme-preview/#{s}"
    files = ~w(/docs /llms.txt /sitemap.xml /robots.txt /r/registry.json /404)

    # One change to the usual theme: every other code is worked out in the browser.
    presets =
      for field <- [:style, :base, :accent],
          value <- MojaUI.Theme.options(field),
          {:ok, theme} = MojaUI.Theme.put(%MojaUI.Theme{}, field, value),
          do: "/theme/#{MojaUI.Theme.encode(theme)}/moja_ui.css"

    Enum.map(MojaUIDocs.Nav.all(), & &1.path) ++ examples ++ previews ++ files ++ presets
  end

  defp crawl(_site, [], pages, faults), do: {pages, faults}

  defp crawl(site, asked, pages, faults) do
    asked =
      asked
      |> Enum.map(fn {path, locale, from} -> {file(site, path, locale), path, locale, from} end)
      |> Enum.uniq_by(&elem(&1, 0))
      |> Enum.reject(fn {file, _, _, _} -> is_map_key(pages, file) end)

    got =
      side_by_side(asked, fn {file, path, locale, from} -> fetch(file, path, locale, from) end)

    faults = Enum.flat_map(got, &Map.get(&1, :faults, [])) ++ faults
    pages = Enum.reduce(got, pages, &Map.put(&2, &1.file, &1))

    next =
      for page <- got,
          link <- page.links,
          do: {link, page.locale, page.path}

    if site.only,
      do: {pages, faults},
      else: crawl(site, Enum.flat_map(next, &more/1), pages, faults)
  end

  # A block has a list of examples that the page shows in the same kind of frame.
  defp more({"/examples/" <> rest = link, locale, from}) do
    with [path, query] <- String.split(rest, "?", parts: 2),
         [component, example] <- String.split(path, "/"),
         %{"frame" => fit} <- URI.decode_query(query) do
      others =
        for {^component, other} <- MojaUIDocs.Examples.names(), other != example do
          {"/examples/#{component}/#{other}?frame=#{fit}", locale, from}
        end

      [{link, locale, from} | others]
    else
      _ -> [{link, locale, from}]
    end
  end

  defp more(link), do: [link]

  # The file of an address, beneath the folder of the site.
  defp file(_site, "/404" <> _, "en"), do: "404.html"
  defp file(_site, "/404" <> _, locale), do: "#{locale}/404.html"

  defp file(site, path, locale) do
    address = Address.site(path, %{base: site.base, locale: locale})
    address = address |> String.split(["?", "#"]) |> hd()
    local = binary_part(address, byte_size(site.base), byte_size(address) - byte_size(site.base))
    local = String.trim_leading(local, "/")
    if local == "" or String.ends_with?(local, "/"), do: local <> "index.html", else: local
  end

  defp fetch(file, path, locale, from) do
    page = %{file: file, path: path, locale: locale, links: [], parts: [], view: nil, body: ""}

    case static_file(path) do
      :there -> page
      :missing -> fault(page, from, "there is no such file")
      nil -> ask(page, from)
    end
  end

  defp fault(page, from, text),
    do: Map.put(page, :faults, ["#{page.path} (#{page.locale}), linked from #{from}: #{text}"])

  defp static_file(path) do
    [name | _] = String.split(path, "?")
    first = name |> String.split("/", trim: true) |> List.first()

    cond do
      first == "assets" -> :there
      first not in MojaUIDocsWeb.static_paths() -> nil
      File.regular?(Path.join([@docs, "priv/static", name])) -> :there
      true -> :missing
    end
  end

  defp ask(page, from) do
    [path | query] = String.split(page.path, ["?", "#"])
    query = List.first(query) || ""
    query = URI.encode_query(Map.put(URI.decode_query(query), "locale", page.locale))
    {conn, components, recorded, diffs} = observed(fn -> request(path <> "?" <> query) end)

    type = conn |> Plug.Conn.get_resp_header("content-type") |> List.first() || ""
    body = Enum.reduce(diffs, conn.resp_body, &places/2)
    page = Map.merge(page, %{status: conn.status, type: type, body: body, inner: inner(diffs)})

    cond do
      conn.status == 404 and path == "/404" ->
        %{page | links: links(page.body)}

      conn.status in 301..302 ->
        [to] = Plug.Conn.get_resp_header(conn, "location")
        %{page | links: [to]} |> Map.put(:to, to)

      conn.status != 200 ->
        fault(page, from, "the app answered #{conn.status}")

      String.starts_with?(type, "text/html") ->
        view(%{page | links: links(page.body)}, path, conn, components, recorded)

      true ->
        page
    end
  end

  # LiveView writes into a page that is not connected no word of where its live components are.
  # Its own diff knows: the same page is written once more, with the number of each.
  defp places(diff, body) do
    marked =
      Diff.to_iodata(diff, fn cid, content ->
        Regex.replace(
          ~r/\A\s*<[\w-]+/,
          IO.iodata_to_binary(content),
          ~s(\\0 data-phx-component="#{cid}")
        )
      end)

    String.replace(body, plain_html(diff), IO.iodata_to_binary(marked), global: false)
  end

  # The HTML of each live component.
  defp inner(diffs) do
    for diff <- diffs do
      Diff.to_iodata(diff, fn cid, content ->
        send(self(), {:inner, cid, IO.iodata_to_binary(content)})
        content
      end)
    end

    collected(%{})
  end

  defp collected(inner) do
    receive do
      {:inner, cid, html} -> collected(Map.put(inner, cid, html))
    after
      0 -> inner
    end
  end

  defp plain_html(diff), do: diff |> Diff.to_iodata() |> IO.iodata_to_binary()

  defp request(path) do
    conn = Plug.Test.conn(:get, path) |> Map.put(:scheme, :https)

    try do
      Endpoint.call(conn, [])
    rescue
      error ->
        reason = with %Plug.Conn.WrapperError{reason: reason} <- error, do: reason
        status = Plug.Exception.status(reason)
        if status != 404, do: IO.puts(Exception.format(:error, reason, __STACKTRACE__))

        body =
          receive do
            {ref, {^status, _headers, body}} when is_reference(ref) -> body
          after
            0 -> ""
          end

        %{conn | status: status, resp_body: body}
    end
  end

  defp links(html) do
    ~r/ (?:href|src)="(\/(?!\/)[^"]*)"/
    |> Regex.scan(html, capture: :all_but_first)
    |> Enum.map(fn [link] -> String.replace(link, "&amp;", "&") end)
    |> Enum.concat(commands(html))
    |> Enum.uniq()
    # What the page's own code answers in the browser (`Browser.request/2`).
    |> Enum.reject(&(&1 =~ ~r{^/theme/([^/]+/use|stop)}))
    # The example of a file that is not there.
    |> Enum.reject(&String.starts_with?(&1, "/missing-"))
  end

  defp commands(html) do
    for [link] <-
          Regex.scan(~r/&quot;href&quot;:&quot;(\/.*?)&quot;/, html, capture: :all_but_first),
        do: link
  end

  # A link to a place in a page needs the place. The examples have links that lead nowhere
  # (`#forgot`), as an example does; the pages may not.
  defp anchors(pages) do
    {examples, others} =
      pages
      |> Enum.filter(&match?(%{type: "text/html" <> _}, &1))
      |> Enum.split_with(&String.starts_with?(&1.path, "/examples/"))

    nowhere = for page <- examples, link <- here(page.body), into: MapSet.new(), do: link

    ids =
      for %{body: body, type: "text/html" <> _} = page <- pages, into: %{} do
        ids = Regex.scan(~r/ id="([^"]+)"/, body, capture: :all_but_first) |> MapSet.new(&hd/1)
        {{path(page.path), page.locale}, ids}
      end

    for page <- others,
        link <- Enum.uniq(page.links ++ here(page.body)),
        not MapSet.member?(nowhere, link),
        [to, "" <> hash] when hash != "" <- [String.split(link, "#", parts: 2)],
        to = if(to == "", do: page.path, else: to),
        found = ids[{path(to), page.locale}],
        found && not MapSet.member?(found, URI.decode(hash)),
        uniq: true,
        do: "#{page.path} (#{page.locale}): no place ##{hash} in #{path(to)}"
  end

  defp here(html),
    do: for([link] <- Regex.scan(~r/ href="(#[^"]+)"/, html, capture: :all_but_first), do: link)

  defp path(address), do: address |> String.split(["?", "#"]) |> hd()

  # --- what a page is made of -----------------------------------------------------------

  # What rendering a page did: its live components with their assigns, the answers of
  # `Browser.recorded/0`, and the diffs that its HTML was written from.
  defp observed(work) do
    Process.put(__MODULE__, [])
    collector = spawn_link(fn -> collect([], [], []) end)
    :erlang.trace(self(), true, [:call, tracer: collector])
    conn = work.()
    :erlang.trace(self(), false, [:call])
    ref = :erlang.trace_delivered(self())

    receive do
      {:trace_delivered, _, ^ref} -> :ok
    end

    send(collector, {:give, self()})

    receive do
      {:answers, answers, diffs} ->
        {conn, Enum.reverse(Process.delete(__MODULE__)), Enum.uniq(answers), diffs}
    end
  end

  defp collect(done, open, diffs) do
    receive do
      {:trace, _, :call, {Diff, _, [diff, _]}} ->
        collect(done, open, [diff | diffs])

      {:trace, _, :call, mfa} ->
        collect(done, [mfa | open], diffs)

      {:trace, _, :return_from, _, result} ->
        collect([{hd(open), result} | done], tl(open), diffs)

      {:give, to} ->
        send(to, {:answers, Enum.reverse(done), diffs})
    end
  end

  defp listen do
    for {m, f, a} <- Map.keys(Browser.recorded()) do
      Code.ensure_loaded!(m)
      :erlang.trace_pattern({m, f, a}, [{:_, [], [{:return_trace}]}], [:local])
    end

    Code.ensure_loaded!(Diff)
    1 = :erlang.trace_pattern({Diff, :to_iodata, 2}, true, [:local])

    :telemetry.attach(
      __MODULE__,
      [:phoenix, :live_component, :update, :start],
      &__MODULE__.component/4,
      nil
    )
  end

  @doc false
  def component(_event, _measure, %{component: module, assigns_sockets: list}, _config) do
    for {assigns, socket} <- list, seen = Process.get(__MODULE__) do
      cid = socket.assigns.myself.cid
      Process.put(__MODULE__, [%{cid: cid, module: module, assigns: assigns} | seen])
    end
  end

  defp view(page, path, conn, components, recorded) do
    case Phoenix.Router.route_info(Router, "GET", path, "") do
      %{phoenix_live_view: {view, _action, _opts, _live_session}} = info ->
        Map.merge(page, %{
          view: view,
          route: {info.route, info.path_params},
          session: Plug.Conn.get_session(conn),
          title: conn.assigns[:page_title],
          components: components,
          recorded: recorded
        })

      _ ->
        page
    end
  end

  # --- the scripts ----------------------------------------------------------------------

  defp scripts(site, pages) do
    c = Bundle.compiler(Path.join(site.work, "compiled"))

    modules = for page <- pages, view?(page), part <- page.components, uniq: true, do: part.module
    {c, alive} = Enum.reduce(modules, {c, %{}}, &alive/2)

    kinds = Map.new(pages, fn page -> {page.file, kind(page, alive)} end)

    dead =
      for page <- pages,
          fault <- dead(page, kinds[page.file]) ++ lost(page, kinds[page.file]),
          do: fault

    sets = for {_, %{set: [_ | _] = set}} <- kinds, uniq: true, do: set

    with [] <- dead, {:ok, {shared, files}} <- Bundle.build(c, [[@search] | sets]) do
      texts =
        for locale <- Address.locales(), into: %{}, do: {locale, Bundle.texts(locale)}

      names = files |> Map.keys() |> Enum.sort() |> Enum.with_index() |> Map.new()

      written =
        [{"site", shared} | for({set, script} <- files, do: {"page-#{names[set]}", script})]
        |> Enum.flat_map(fn {name, script} ->
          [
            {name, script}
            | for({l, all} <- texts, do: {"#{name}-#{l}", Bundle.texts_js(script, l, all)})
          ]
        end)
        |> Enum.reject(fn {_, script} -> script == "" end)

      digests = minified(site, written)
      # The scripts of a set, in one language, in the order of loading.
      tags = fn name, locale ->
        Enum.flat_map([name, "#{name}-#{locale}"], &List.wrap(digests[&1]))
      end

      {:ok,
       %{
         kinds: kinds,
         sets: files,
         tags: fn sets, locale ->
           Enum.flat_map(["site" | Enum.map(sets, &"page-#{names[&1]}")], &tags.(&1, locale))
         end
       }}
    else
      {:error, faults} -> {:error, faults}
      faults -> {:error, faults}
    end
  end

  defp view?(page), do: not is_nil(page.view)

  # A live component runs in the browser when something can change in it: it handles events,
  # it ticks, it reads the page's query, or it says what time it is. The others are HTML.
  defp alive(module, {c, known}) do
    {c, mod} = Compiler.module(c, module)

    atoms = for {_, fun} <- mod.funs, atom <- fun.atoms, uniq: true, do: atom
    calls = for {_, fun} <- mod.funs, call <- fun.calls, uniq: true, do: call

    alive? =
      Enum.any?([handle_event: 3, handle_async: 3], &MapSet.member?(mod.exports, &1)) or
        (function_exported?(module, :tick?, 0) and module.tick?()) or
        Enum.any?([:query, :params], &(&1 in atoms)) or
        Enum.any?(calls, &(&1 in clocks()))

    {c, Map.put(known, module, alive?)}
  end

  defp clocks do
    [{Date, :utc_today, 0}, {DateTime, :utc_now, 0}, {NaiveDateTime, :utc_now, 0}] ++
      [{NaiveDateTime, :local_now, 0}, {Time, :utc_now, 0}, {System, :system_time, 1}]
  end

  # How a page lives: `set` are the modules that its own script needs, `parts` the live
  # components that run in the page as it was written.
  defp kind(page, alive) do
    cond do
      not view?(page) ->
        nil

      own?(page.view) or patches?(page) ->
        modules = for part <- page.components, uniq: true, do: part.module
        %{view: page.view, set: Enum.sort(Enum.uniq([page.view | modules])), parts: []}

      true ->
        parts = Enum.filter(page.components, &alive[&1.module])
        set = parts |> Enum.map(& &1.module) |> Enum.uniq() |> Enum.sort()
        %{view: Page, set: set, parts: parts}
    end
  end

  # A view that answers events or messages itself runs as it is.
  defp own?(view),
    do:
      view not in @parted and
        (function_exported?(view, :handle_event, 3) or function_exported?(view, :handle_info, 2))

  # A view with links that change its own query, outside its live components, answers them
  # itself (`handle_params`).
  defp patches?(%{view: view}) when view in @parted, do: false

  defp patches?(page) do
    own = Regex.compile!(~s(href="[^"]*" data-phx-link="patch"))
    here = path(page.path)

    count = fn html ->
      Regex.scan(own, html)
      |> Enum.count(fn [link] ->
        [_, to] = Regex.run(~r/href="([^"]*)"/, link)
        to =~ "?" and path(to) in ["", here]
      end)
    end

    within = for {_cid, html} <- page.inner, do: count.(html)
    count.(page.body) > Enum.sum(within)
  end

  # An example that asks its server for something and has no code to answer is dead there too.
  defp dead(%{path: "/examples/" <> _} = page, %{view: Page, parts: []}) do
    for [_, name, value] <-
          Regex.scan(~r/ phx-(click|change|submit|keydown|keyup|blur|focus)="([^"]*)"/, page.body),
        not String.starts_with?(value, "[") or value =~ "&quot;push&quot;",
        do: "#{page.path}: phx-#{name}=\"#{value}\" has nothing that answers"
  end

  defp dead(_, _), do: []

  # A part whose place in the page is not known would stand still.
  defp lost(page, %{parts: parts}) do
    for part <- parts,
        length(String.split(page.body, ~s( data-phx-component="#{part.cid}"))) != 2,
        do: "#{page.path}: #{inspect(part.module)} has no place of its own in the page"
  end

  defp lost(_, _), do: []

  # --- the assets -----------------------------------------------------------------------

  defp assets(site) do
    [css, js] =
      Task.await_many(
        [Task.async(fn -> css(site) end), Task.async(fn -> js(site) end)],
        :infinity
      )

    searches =
      for locale <- Address.locales(), into: %{} do
        MojaUIDocsWeb.Plugs.Locale.put_locale(locale)
        name = "search-#{locale}.json"
        {name, digested(site, "assets/" <> name, json(pack(MojaUIDocs.Nav.search())))}
      end

    for {component, example} = name <- MojaUIDocs.Examples.names() do
      source = MojaUIDocs.Examples.source(component, example)
      put(site, "r/examples/#{elem(name, 0)}/#{elem(name, 1)}.ex", source)
    end

    for {component, _} <- Enum.uniq_by(MojaUIDocs.Examples.names(), &elem(&1, 0)),
        {example, code} <- MojaUIDocs.GoEdition.examples(component),
        do: put(site, "r/go/#{component}/#{example}.templ", code)

    for file <- Path.wildcard(Path.join(@docs, "../priv/registry/components/*.ex")),
        do: put(site, "r/components/" <> Path.basename(file), File.read!(file))

    for name <- MojaUIDocsWeb.static_paths(), name != "assets" do
      from = Path.join([@docs, "priv/static", name])
      if File.exists?(from), do: File.cp_r!(from, Path.join(site.out, name))
    end

    {:ok, Map.merge(js, %{css: css, searches: searches})}
  end

  defp css(site) do
    file = Path.join(site.work, "app.css")

    Application.put_env(:tailwind, :export,
      args: ["--input=assets/css/app.css", "--output=#{file}", "--minify"],
      cd: @docs,
      env: Application.fetch_env!(:tailwind, :moja_ui_docs)[:env]
    )

    status = Tailwind.install_and_run(:export, [])

    # macOS kills a program whose signature it does not accept.
    if status != 0 do
      Mix.raise(
        "tailwind stopped with status #{status}" <>
          if(status == 137 and match?({:unix, :darwin}, :os.type()),
            do:
              ". If macOS refuses it, sign it: codesign --force --sign - #{Tailwind.bin_path()}",
            else: ""
          )
      )
    end

    digested(site, "assets/css/app.css", Address.css(File.read!(file), site))
  end

  # The scripts that a page fetches when it needs them, beside its own: `data-rich-text` on the
  # script tag says where rich_text.js is.
  @loaded ~w(echarts rich_text emoji)

  @doc false
  def loaded, do: @loaded

  defp js(site) do
    dir = Path.join(site.work, "js")

    esbuild(
      ["static/static.js" | Enum.map(@loaded, &"js/#{&1}.js")] ++
        ~w(--bundle --target=es2022 --entry-names=[name]) ++
        small() ++
        ~w(--define:process.env.NODE_ENV="production" --alias:@=. --outdir=#{dir}),
      env:
        for(
          {name, path} <- Application.fetch_env!(:esbuild, :moja_ui_docs)[:env],
          do: {name, path}
        )
    )

    for name <- ["static" | @loaded], into: %{} do
      text = File.read!(Path.join(dir, name <> ".js"))
      {String.to_atom(name), digested(site, "assets/js/#{name}.js", text)}
    end
  end

  # Writes the scripts small, all at once.
  defp minified(site, scripts) do
    dir = Path.join(site.work, "generated")
    File.rm_rf!(dir)
    File.mkdir_p!(dir)
    side_by_side(scripts, fn {name, text} -> File.write!(Path.join(dir, name <> ".js"), text) end)
    out = Path.join(dir, "min")
    files = for {name, _} <- scripts, do: Path.join(dir, name <> ".js")
    esbuild(files ++ small() ++ ~w(--target=es2022 --outdir=#{out}), [])

    scripts
    |> side_by_side(fn {name, _} ->
      {name, digested(site, "assets/js/#{name}.js", File.read!(Path.join(out, name <> ".js")))}
    end)
    |> Map.new()
  end

  # `EXPORT_READABLE=1` leaves the names in the scripts, to look for a fault.
  defp small, do: if(System.get_env("EXPORT_READABLE"), do: [], else: ["--minify"])

  # The esbuild that the library itself is built with.
  defp esbuild(args, opts) do
    bin = Path.join(@docs, "../js/node_modules/.bin/esbuild")

    if not File.exists?(bin),
      do: Mix.raise("esbuild is missing: run `pnpm install` in js/ first")

    options = [cd: Path.join(@docs, "assets"), stderr_to_stdout: true] ++ opts

    case System.cmd(bin, args ++ ["--log-level=error"], options) do
      {_, 0} -> :ok
      {text, _} -> Mix.raise("esbuild: " <> text)
    end
  end

  # A file whose name changes with its content, so a browser may keep it for good.
  defp digested(site, name, text) do
    hash = :crypto.hash(:md5, text) |> Base.encode16(case: :lower) |> binary_part(0, 10)
    ext = Path.extname(name)
    name = String.trim_trailing(name, ext) <> "-" <> hash <> ext
    put(site, name, text)
    name
  end

  defp put(site, name, text) do
    path = Path.join(site.out, name)
    File.mkdir_p!(Path.dirname(path))
    File.write!(path, text)
  end

  # --- the files ------------------------------------------------------------------------

  defp write(site, pages, assets, scripts) do
    faults =
      pages
      |> side_by_side(fn page ->
        try do
          if page.body != "" or page[:to],
            do: put(site, page.file, text(site, page, assets, scripts))

          []
        catch
          {:unpackable, what} -> ["#{page.path}: #{what} cannot go to the browser as data"]
        end
      end)
      |> Enum.concat()

    if faults == [], do: :ok, else: {:error, faults}
  end

  defp text(site, %{to: to} = page, _assets, _scripts) do
    to = Address.site(to, where(site, page))

    """
    <!DOCTYPE html>
    <meta charset="utf-8" />
    <title>mojaui</title>
    <link rel="canonical" href="#{site.origin}#{to}" />
    <meta http-equiv="refresh" content="0; url=#{to}" />
    <a href="#{to}">mojaui</a>
    """
  end

  defp text(site, %{type: "text/html" <> _} = page, assets, scripts) do
    kind = scripts.kinds[page.file]
    parts = (kind && kind.parts) || []

    page.body
    |> plain(parts)
    |> Address.html(where(site, page))
    |> absolute(site, page)
    |> String.replace(
      ~s(href="#{site.base}/assets/css/app.css"),
      ~s(href="#{site.base}/#{assets.css}")
    )
    |> tags(site, page, kind, assets, scripts)
  end

  # Markdown and the lists for machines.
  defp text(site, page, _assets, _scripts) do
    body =
      Regex.replace(~r/(\]\()(\/[^)\s]*)/, page.body, fn _, before, address ->
        before <> Address.site(address, where(site, page))
      end)

    absolute(body, site, page)
  end

  defp where(site, page), do: %{base: site.base, locale: page.locale}

  defp absolute(text, site, page) do
    Regex.replace(~r/#{Regex.escape(site.origin)}(\/[^"\s<)]*)?/, text, fn _, address ->
      if address == "",
        do: site.origin <> site.base,
        else: site.origin <> Address.site(address, where(site, page))
    end)
  end

  # Without what only a server gives a page: signatures, random names, numbers of components.
  # A part that lives in the browser keeps a mark.
  defp plain(html, parts) do
    places = parts |> Enum.with_index() |> Map.new(fn {part, i} -> {to_string(part.cid), i} end)

    html =
      Regex.replace(~r/ data-phx-component="(\d+)"/, html, fn _, cid ->
        if i = places[cid], do: ~s( data-moja-part="#{i}"), else: ""
      end)

    html =
      html
      |> String.replace(~r/ data-phx-session="[^"]*"/, ~s( data-phx-session="page"))
      |> String.replace(~r/ data-phx-static="[^"]*"/, ~s( data-phx-static=""))
      |> String.replace(~r/(name="csrf-token" content=")[^"]*/, "\\1page")
      |> String.replace(~r/(name="_csrf_token"[^>]* value=")[^"]*/, "\\1page")

    ~r/phx-[A-Za-z0-9_-]{16}(?=")/
    |> Regex.scan(html)
    |> Enum.uniq()
    |> Enum.with_index()
    |> Enum.reduce(html, fn {[id], i}, html -> String.replace(html, id, "phx-page-#{i}") end)
  end

  defp tags(html, _site, page, nil, _assets, _scripts) do
    if page.path == "/404",
      do: String.replace(html, "</title>", "</title>" <> elsewhere(), global: false),
      else: html
  end

  defp tags(html, site, page, kind, assets, scripts) do
    # The view of the page, and the search beside it.
    views = Regex.scan(~r/<\w+ id="([^"]+)"( data-phx-main)? data-phx-session/, html)
    [id] = for [_, id, _main] <- views, do: id
    search = List.first(for [_, id] <- views, do: id)
    search? = search != nil
    code? = search? or kind.set != []
    sets = Enum.reject([search? && [@search], kind.set != [] && kind.set], &(&1 in [false, nil]))

    data = %{
      base: site.base,
      locale: page.locale,
      vsn: to_string(Application.spec(:phoenix_live_view, :vsn)),
      files: assets.searches,
      backends: Enum.map(Bundle.backends(), &to_string/1),
      code: code?,
      shared:
        if(code?, do: [], else: Enum.map(scripts.tags.([], page.locale), &"#{site.base}/#{&1}")),
      bar: search? && bar(site, page),
      page: %{
        id: id,
        view: pack(kind.view),
        session: pack(Map.take(page.session, ["locale"])),
        title: page.title,
        paths: paths(site, page),
        own: kind.view != Page,
        parts: for(part <- kind.parts, do: pack(part(part)))
      },
      search: search? && [search, pack(@search)],
      recorded: for({call, answer} <- page.recorded, kind.set != [], do: recorded(call, answer))
    }

    src = fn name -> ~s(<script defer src="#{site.base}/#{name}"></script>) end

    loaded =
      Enum.map_join(@loaded, " ", fn name ->
        address = Map.fetch!(assets, String.to_existing_atom(name))
        ~s(data-#{String.replace(name, "_", "-")}="#{site.base}/#{address}")
      end)

    first = ~s(<script defer src="#{site.base}/#{assets.static}" #{loaded}></script>)

    code = if code?, do: Enum.map(scripts.tags.(sets, page.locale), src), else: []
    data = ~s(<script type="application/json" id="moja-static">#{json(data)}</script>)

    html
    |> String.replace(~r/<script[^>]*src="[^"]*\/assets\/js\/app\.js"[^>]*>\s*<\/script>/, fn _ ->
      IO.iodata_to_binary([first | code])
    end)
    |> String.replace("</head>", early(page) <> "</head>", global: false)
    |> String.replace("</body>", data <> "</body>")
  end

  defp part(%{module: module, assigns: assigns}) do
    {id, assigns} = Map.pop(assigns, :id)
    %{module: module, id: id, assigns: Map.drop(assigns, [:module, :flash, :__changed__])}
  end

  defp recorded({m, f, args}, answer) do
    answer = Browser.recorded()[{m, f, length(args)}].(answer)
    [to_string(m), "#{f}/#{length(args)}", Enum.map(args, &pack/1), pack(answer)]
  end

  # The addresses that are this file: `/themes` and `/themes/:preset`, but not another chart.
  defp paths(site, page) do
    {route, params} = page.route

    others =
      for %{
            plug: Phoenix.LiveView.Plug,
            path: pattern,
            metadata: %{phoenix_live_view: {view, _, _, _}}
          } <-
            Phoenix.Router.routes(Router),
          view == page.view and pattern != route,
          file(site, pattern, page.locale) == page.file,
          do: [pattern, pack(%{})]

    [[path(page.path), pack(params)] | others]
  end

  # The strip that says a theme is on trial, with a mark for its code: the theme is the
  # reader's, in their browser, so the export cannot know it.
  defp bar(site, page) do
    MojaUIDocsWeb.Plugs.Locale.put_locale(page.locale)

    %{code: "PRESET", path: "/", __changed__: nil}
    |> SiteThemeBar.bar()
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
    |> Address.html(where(site, page))
    |> String.replace("preset=PRESET", "preset=\u0001")
  end

  # Before the first paint: the theme that the reader tries on the whole site, or that the
  # theme builder around this frame shows.
  defp early(%{path: "/theme-preview/" <> _}) do
    """
    <script>
      try {
        const css = parent.document.getElementById("theme-builder")?.dataset.css;
        if (css) document.getElementById("site-theme").textContent = css;
      } catch (_) {}
    </script>
    """
  end

  defp early(_page) do
    """
    <script>
      try {
        const theme = JSON.parse(localStorage.getItem("moja-docs:site-theme"));
        if (theme) {
          const style = document.createElement("style");
          style.id = "site-theme";
          style.textContent = theme.css;
          document.head.append(style);
        }
      } catch (_) {}
    </script>
    """
  end

  # A preset has an address of its own and no file: the page for unknown addresses knows.
  defp elsewhere do
    """
    <script>
      const theme = location.pathname.match(/^(.*\\/themes\\/)([^/]+)\\/?$/);
      if (theme) {
        const query = new URLSearchParams(location.search);
        query.set("preset", decodeURIComponent(theme[2]));
        location.replace(theme[1] + "?" + query + location.hash);
      }
    </script>
    """
  end

  # --- terms as data --------------------------------------------------------------------

  @doc "A term as JSON that `unpack` in `assets/static/server.js` reads."
  def pack(nil), do: nil
  def pack(x) when is_boolean(x) or is_integer(x), do: x
  def pack(x) when is_binary(x), do: x
  def pack(x) when is_atom(x), do: ["a", Atom.to_string(x)]
  def pack(x) when is_float(x), do: ["f", x]
  def pack(x) when is_list(x), do: ["l" | Enum.map(x, &pack/1)]
  def pack(x) when is_tuple(x), do: ["t" | x |> Tuple.to_list() |> Enum.map(&pack/1)]

  def pack(x) when is_map(x),
    do: [
      "m"
      | x |> Map.to_list() |> Enum.sort() |> Enum.flat_map(fn {k, v} -> [pack(k), pack(v)] end)
    ]

  def pack(x), do: throw({:unpackable, inspect(x)})

  defp json(term), do: term |> Jason.encode!() |> String.replace("</", "<\\/")
end
