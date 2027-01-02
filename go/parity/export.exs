# Renders with the LiveView edition what the Go edition is compared with, one
# file for each component: go/parity/golden/<component>.json. It holds
#
#   * each example of the docs site that the browser tests of the component open,
#     and `basic`, in Kiswahili: a text that is not translated shows up there;
#   * the cases of go/parity/cases/<component>.exs, in English, and in Kiswahili
#     where that differs.
#
#     cd docs && mix run --no-start ../go/parity/export.exs [--check] [--all --out=folder] [component ...]
#
# Without a name it takes every component that has a file in go/ui or in
# go/parity/cases. With --check it writes nothing and fails when a file is not
# current. --all takes every example, for a comparison that is not kept: it
# writes to another folder (internal/check -all does this).

defmodule Parity.Cases do
  @moduledoc false
  # `cases/0` gives a list of `{name, ~H"..."}`.
  defmacro __using__(_) do
    quote do
      use Phoenix.Component
    end
  end
end

defmodule Parity do
  @moduledoc false
  @here __DIR__
  @root Path.expand("../..", __DIR__)
  @registry Path.join(@root, "priv/registry")
  @clock ~r/utc_today|utc_now|local_now|DateTime\.now/

  def run(args) do
    {flags, names} = Enum.split_with(args, &String.starts_with?(&1, "--"))
    names = if names == [], do: every(), else: names
    all? = "--all" in flags

    out =
      Enum.find_value(
        flags,
        @here <> "/golden",
        &with("--out=" <> out <- &1, do: out, else: (_ -> nil))
      )

    if all? and out == @here <> "/golden", do: raise("--all needs --out=folder")

    stale =
      names
      |> Task.async_stream(&file(&1, out, all?, "--check" in flags), timeout: :infinity)
      |> Enum.flat_map(fn {:ok, stale} -> stale end)

    if stale != [], do: raise("not current: #{Enum.join(stale, ", ")} (run this without --check)")
    IO.puts("#{length(names)} components.")
  end

  defp every do
    ported = Path.wildcard(@here <> "/../ui/*.templ") |> Enum.map(&Path.basename(&1, ".templ"))
    cases = Path.wildcard(@here <> "/cases/*.exs") |> Enum.map(&Path.basename(&1, ".exs"))
    golden = Path.wildcard(@here <> "/golden/*.json") |> Enum.map(&Path.basename(&1, ".json"))

    (ported ++ cases ++ golden)
    |> Enum.uniq()
    |> Enum.filter(&File.dir?(Path.join([@registry, "examples", &1])))
    |> Enum.sort()
  end

  defp file(name, out, all?, check?) do
    path = Path.join(out, name <> ".json")
    old = File.read(path)
    now = DateTime.utc_now() |> DateTime.truncate(:second)
    clock? = clock?(name)

    # What tells the date of today is compared as it was on the day it was written.
    now = if check? and clock?, do: written(old) || now, else: now

    if check? and clock? and DateTime.to_date(now) != Date.utc_today() do
      IO.puts("#{name}: shows the date, and was written on #{DateTime.to_date(now)}: not checked")
      []
    else
      lines =
        (examples(name, all?) ++ cases(name))
        |> Enum.map_join(",\n", &("    " <> Jason.encode!(&1)))

      now = if clock?, do: ~s(  "now": "#{DateTime.to_iso8601(now)}",\n), else: ""
      json = "{\n#{now}  \"cases\": [\n#{lines}\n  ]\n}\n"

      if old != {:ok, json} and not check?, do: File.write!(path, json)
      if old != {:ok, json} and check?, do: [name], else: []
    end
  end

  defp written({:ok, json}) do
    with %{"now" => now} <- Jason.decode!(json),
         {:ok, now, _} <- DateTime.from_iso8601(now),
         do: now,
         else: (_ -> nil)
  end

  defp written(_), do: nil

  # A component that reads the clock, or uses one that does.
  defp clock?(name), do: Enum.any?(closure([name], []), &(source(&1) =~ @clock))

  defp closure([], seen), do: seen

  defp closure([name | rest], seen) do
    if name in seen,
      do: closure(rest, seen),
      else: closure(entry(name)["depends_on"] ++ rest, [name | seen])
  end

  defp entry(name) do
    case File.read(Path.join([@registry, "components", name <> ".json"])) do
      {:ok, json} -> Map.put_new(Jason.decode!(json), "depends_on", [])
      _ -> %{"depends_on" => []}
    end
  end

  defp source(name) do
    [
      Path.join([@registry, "components", name <> ".ex"])
      | Path.wildcard(Path.join([@registry, "examples", name, "*.ex"]))
    ]
    |> Enum.filter(&File.exists?/1)
    |> Enum.map_join(&File.read!/1)
  end

  # Examples ------------------------------------------------------------------

  defp examples(name, all?) do
    for example <- if(all?, do: all(name), else: wanted(name)) do
      module = MojaUIDocs.Examples.module_for(name, example)
      page = "/examples/#{name}/"

      assigns = %{
        id: "example",
        query: %{},
        this_page: page <> example,
        next_page: page <> last(name)
      }

      html =
        Gettext.with_locale("sw", fn ->
          Phoenix.LiveViewTest.__render_component__(nil, module, assigns, [])
        end)

      %{name: "example " <> example, locale: "sw", html: clean(html)}
    end
  end

  defp last(name), do: Enum.max(all(name))

  defp all(name),
    do:
      Path.wildcard(Path.join([@registry, "examples", name, "*.ex"]))
      |> Enum.map(&Path.basename(&1, ".ex"))
      |> Enum.sort()

  # All of them when there is no component, only examples of how to build one.
  defp wanted(name) do
    all = all(name)

    if File.exists?(Path.join([@registry, "components", name <> ".ex"])) do
      named =
        Regex.scan(~r/"([a-z0-9_]+)"/, specs(name), capture: :all_but_first) ++
          Regex.scan(~r/"#{name}",\s*"([a-z0-9_]+)"/, every_spec(), capture: :all_but_first) ++
          Regex.scan(~r/["\/]#{name}\/([a-z0-9_]+)/, every_spec(), capture: :all_but_first)

      named = List.flatten(named)
      first = if "basic" in all, do: "basic", else: hd(all)
      Enum.filter(all, &(&1 == first or &1 in named))
    else
      all
    end
  end

  # dropdown_menu_extras.spec.ts belongs to dropdown_menu, and input_group's to
  # input_group, not to input.
  defp specs(name) do
    for path <- Path.wildcard(@root <> "/e2e/tests/*.spec.ts"),
        spec = Path.basename(path, ".spec.ts"),
        spec == name or (String.starts_with?(spec, name <> "_") and owner(spec) == name),
        into: "",
        do: File.read!(path)
  end

  defp owner(spec) do
    Path.wildcard(@registry <> "/examples/*")
    |> Enum.map(&Path.basename/1)
    |> Enum.filter(&(spec == &1 or String.starts_with?(spec, &1 <> "_")))
    |> Enum.max_by(&String.length/1)
  end

  defp every_spec,
    do: Path.wildcard(@root <> "/e2e/tests/*.spec.ts") |> Enum.map_join(&File.read!/1)

  # Cases ---------------------------------------------------------------------

  defp cases(name) do
    path = Path.join([@here, "cases", name <> ".exs"])

    if File.exists?(path) do
      [{module, _} | _] = Code.compile_file(path)

      for {name, rendered} <- module.cases(),
          en = render(rendered, "en"),
          {locale, html} <- [{"en", en}, {"sw", render(rendered, "sw")}],
          locale == "en" or html != en,
          do: %{name: name, locale: locale, html: html}
    else
      []
    end
  end

  # A `~H` is rendered when it is turned into text, so the locale is set then.
  defp render(rendered, locale) do
    Gettext.with_locale(locale, fn ->
      rendered |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary() |> clean()
    end)
  end

  # The same text each time: without the source lines and file names that
  # LiveView adds in development, with the attributes of an element and the keys
  # of its JSON in order, and with no ref or token that is made by chance.
  defp clean(html) do
    html = String.replace(html, ~r/ data-phx-loc="\d+"|<!--.*?-->/s, "")

    html =
      Regex.scan(~r/<input[^>]* type="file"[^>]*>/, html)
      |> Enum.reduce(html, fn [input], html ->
        with [_, ref] <- Regex.run(~r/ data-phx-upload-ref="([^"]+)"/, input),
             [_, name] <- Regex.run(~r/ name="([^"]+)"/, input),
             do: String.replace(html, ref, "upload-" <> name),
             else: (_ -> html)
      end)

    html = Regex.replace(~r/(name="_csrf_token"[^>]* value=")[^"]*/, html, "\\1")

    Regex.replace(~r/<([a-z][\w-]*)((?:\s+[^\s=>"\/]+(?:="[^"]*")?)+)(\s*\/?>)/i, html, fn _,
                                                                                           tag,
                                                                                           given,
                                                                                           close ->
      attributes =
        Regex.scan(~r/([^\s=>"\/]+)(?:="([^"]*)")?/, given, capture: :all_but_first)
        |> Enum.map(fn
          [name] -> name
          [name, value] -> ~s(#{name}="#{ordered(value)}")
        end)
        |> Enum.sort()

      "<" <> Enum.join([tag | attributes], " ") <> close
    end)
  end

  defp ordered("{" <> _ = json), do: reorder(json)
  defp ordered("[" <> _ = json), do: reorder(json)
  defp ordered(value), do: value

  @escapes [{"&quot;", "\""}, {"&#39;", "'"}, {"&lt;", "<"}, {"&gt;", ">"}, {"&amp;", "&"}]

  defp reorder(value) do
    plain =
      Enum.reduce(@escapes, value, fn {escaped, char}, text ->
        String.replace(text, escaped, char)
      end)

    case Jason.decode(plain, objects: :ordered_objects) do
      {:ok, json} -> json |> sort() |> Jason.encode!() |> Plug.HTML.html_escape()
      _ -> value
    end
  end

  defp sort(%Jason.OrderedObject{values: values}),
    do: %Jason.OrderedObject{
      values:
        values
        |> Enum.map(fn {key, value} -> {key, sort(value)} end)
        |> Enum.sort_by(&elem(&1, 0))
    }

  defp sort(list) when is_list(list), do: Enum.map(list, &sort/1)
  defp sort(value), do: value
end

{:ok, _} = Application.ensure_all_started(:gettext)
{:ok, _} = Supervisor.start_link([TwMerge.Cache], strategy: :one_for_one)
Parity.run(System.argv())
