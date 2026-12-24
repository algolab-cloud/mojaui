defmodule MojaUIDocs.Guides do
  @moduledoc """
  The text of the guides, `priv/guides/<locale>/<slug>.md`. A guide starts with
  `# Title`. A first paragraph that is short and followed by more is the page's
  description, shown under the title.
  """

  @description_limit 260

  @doc "The guides in navigation order, `[{slug, title}]`."
  def pages, do: MojaUIDocsWeb.GuideLive.pages()

  @doc "The title, description and body of a guide. Falls back to English."
  @spec load(String.t(), String.t()) :: %{
          title: String.t(),
          description: String.t() | nil,
          body: String.t()
        }
  def load(slug, locale) do
    text = slug |> read(locale) |> String.trim()

    {title, rest} =
      case Regex.run(~r/\A# +([^\n]+)\n*([\s\S]*)\z/, text) do
        [_, title, rest] -> {String.trim(title), rest}
        nil -> {nil, text}
      end

    {description, body} = lead(rest)
    title = title || Enum.find_value(pages(), slug, fn {s, t} -> if s == slug, do: t end)
    %{title: title, description: description, body: body}
  end

  @doc "The file as it is written."
  @spec read(String.t(), String.t()) :: String.t()
  def read(slug, locale) do
    dir = Application.app_dir(:moja_ui_docs, "priv/guides")

    Enum.find_value([locale, "en"], "", fn l ->
      case File.read(Path.join([dir, l, slug <> ".md"])) do
        {:ok, body} -> body
        {:error, _} -> nil
      end
    end)
  end

  defp lead(text) do
    case String.split(text, ~r/\n[ \t]*\n/, parts: 2) do
      [first, rest] ->
        if first =~ ~r/\A[\p{L}`*]/u and not (first =~ ~r/\A\* |:\z/) and
             String.length(first) <= @description_limit,
           do: {String.replace(first, ~r/\s*\n\s*/, " "), rest},
           else: {nil, text}

      [_] ->
        {nil, text}
    end
  end
end
