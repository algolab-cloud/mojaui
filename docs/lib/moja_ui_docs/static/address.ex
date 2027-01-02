defmodule MojaUIDocs.Static.Address do
  @moduledoc """
  Where a page of the app stands on the static site. The app knows `/components/button` and
  `?locale=sw`; a server of files has `/mojaui/sw/components/button/`.

  The export uses these rules for the HTML, and the browser uses the same code, compiled, for
  what the page changes later. `site/2` goes out and `local/2` comes back.
  """

  @locales ~w(en sw)
  @default "en"
  # Files that are the same in every language.
  @files ~w(assets fonts images r theme favicon.ico favicon.svg registry.json robots.txt sitemap.xml static)
  # The parameters that choose other HTML, not only another state: each is a file of its own.
  @frame "frame"

  def locales, do: @locales

  @doc """
  The address on the site of a path of the app, or the text itself when it is no such path.
  `base` is where the site stands (`"/mojaui"` or `""`) and `locale` the language of the page
  with the link.
  """
  def site("//" <> _ = other, _where), do: other

  def site("/" <> _ = address, %{base: base, locale: locale}) do
    {path, query, hash} = parts(address)
    segments = String.split(path, "/", trim: true)
    params = decode(query)
    {chosen, params} = take(params, "locale")
    locale = if chosen in @locales, do: chosen, else: locale

    if there?(path, segments, base),
      do: address,
      else: site(path, segments, params, hash, base, locale)
  end

  def site(other, _where), do: other

  # An address of the site already: the browser meets the export's own HTML again.
  defp there?(path, segments, base),
    do:
      (base != "" and (path == base or String.starts_with?(path, base <> "/"))) or
        (segments != [] and hd(segments) in @locales)

  defp site(path, segments, params, hash, base, locale) do
    if segments != [] and hd(segments) in @files do
      base <> path <> join("?", encode(params)) <> join("#", hash)
    else
      {segments, params} = fold(segments, params)
      lang = if locale == @default, do: [], else: [locale]
      path = Enum.map_join(lang ++ segments, &("/" <> &1))
      # A file with a name of its own (`button.md`, `llms.txt`) has no slash at the end.
      slash = if segments != [] and List.last(segments) =~ ~r/\.[a-z]+\z/, do: "", else: "/"
      base <> path <> slash <> join("?", encode(params)) <> join("#", hash)
    end
  end

  @doc "The way back: the path of the app and the language, from an address of the site."
  def local(address, %{base: base}) do
    {path, query, hash} = parts(address)

    path =
      if base != "" and String.starts_with?(path, base <> "/"),
        do: String.replace_prefix(path, base, ""),
        else: if(path == base, do: "/", else: path)

    {locale, segments} =
      case String.split(path, "/", trim: true) do
        [locale | rest] when locale in @locales -> {locale, rest}
        segments -> {@default, segments}
      end

    {segments, params} = unfold(segments, decode(query))
    {"/" <> Enum.join(segments, "/") <> join("?", encode(params)) <> join("#", hash), locale}
  end

  # A preset has no file of its own: there are as many as numbers. And a frame of a block is
  # another page than the example alone.
  defp fold(["themes", preset], params), do: {["themes"], [{"preset", preset} | params]}

  defp fold(["examples", component, example], params) do
    case take(params, @frame) do
      {nil, params} -> {["examples", component, example], params}
      {fit, params} -> {["examples", component, example, "frame-" <> fit], params}
    end
  end

  defp fold(segments, params), do: {segments, params}

  defp unfold(["examples", component, example, "frame-" <> fit], params),
    do: {["examples", component, example], [{@frame, fit} | params]}

  defp unfold(segments, params), do: {segments, params}

  @doc """
  HTML, or a piece of it as LiveView sends it, with the addresses of the site in place of the
  app's: attributes, the commands of `Phoenix.LiveView.JS` and the files that a style names.
  Text is left alone. A link of the app to another page is an ordinary link here.
  """
  def html(html, where) do
    html
    |> replace(
      ~r/( (?:href|src|action|poster|data-markdown|data-echarts|data-rich-text|data-emoji)=")(\/[^"]*)/,
      fn _, before, address -> before <> escaped(address, where) end
    )
    |> replace(~r/(&quot;(?:href|src)&quot;:&quot;)(\/.*?)(?=&quot;)/, fn _, before, address ->
      before <> escaped(address, where)
    end)
    |> css(where)
    |> String.replace(~s( data-phx-link="redirect"), "")
  end

  defp replace(text, pattern, fun), do: Regex.replace(pattern, text, fun)

  defp escaped(address, where) do
    address
    |> String.replace("&amp;", "&")
    |> site(where)
    |> String.replace("&", "&amp;")
  end

  @doc "A style sheet whose files are the site's."
  def css(text, %{base: base}) do
    Regex.replace(~r/(url\((?:"|'|&quot;|&\#39;)?)(\/(?!\/)[^"')&]*)/, text, fn _, before, path ->
      if base != "" and String.starts_with?(path, base <> "/"),
        do: before <> path,
        else: before <> base <> path
    end)
  end

  defp parts(address) do
    {address, hash} = cut(address, "#")
    {path, query} = cut(address, "?")
    {path, query, hash}
  end

  defp cut(text, mark) do
    case String.split(text, mark, parts: 2) do
      [text] -> {text, ""}
      [text, rest] -> {text, rest}
    end
  end

  defp decode(query),
    do: for(pair <- String.split(query, "&", trim: true), do: cut(pair, "="))

  defp encode(params), do: Enum.map_join(params, "&", fn {k, v} -> k <> "=" <> v end)

  defp take(params, name) do
    case List.keytake(params, name, 0) do
      {{_, value}, rest} -> {value, rest}
      nil -> {nil, params}
    end
  end

  defp join(_mark, ""), do: ""
  defp join(mark, text), do: mark <> text
end
