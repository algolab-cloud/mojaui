defmodule MojaUIDocs.GoEdition do
  @moduledoc """
  What the pages say of the Go edition (`go/`): the Go code of each example and
  the fields of each component, from `priv/go/<component>.json`. Those files are
  written from the Go sources: `cd go && go run ./internal/site`.
  """
  use Gettext, backend: MojaUIDocs.Gettext

  alias MojaUIDocs.Examples

  @module "github.com/algolab-cloud/mojaui/go"

  @doc "What a Go app runs once to have the components."
  def command, do: "go get #{@module}@main"

  @doc "What a page of a Go app imports."
  def import, do: ~s(import "#{@module}/ui")

  @typedoc "A field of a props struct."
  @type field :: %{name: String.t(), type: String.t(), doc: String.t()}

  @doc "The Go code of an example as it reads in an app, or `nil`."
  @spec example(String.t(), String.t()) :: String.t() | nil
  def example(component, name),
    do: with(%{"examples" => %{^name => code}} <- read(component), do: code, else: (_ -> nil))

  @doc "The Go code of all examples of a component, by their names."
  @spec examples(String.t()) :: %{String.t() => String.t()}
  def examples(component), do: (read(component) || %{})["examples"] || %{}

  @doc """
  The Go reference of a component: its `parts` and `types` with their fields,
  and its `funcs`. What no comment in the Go code says is taken from
  `functions`, the attributes and slots of the LiveView component, which have
  the same meaning; in Kiswahili that comes first, for the Go code is in English.
  `nil` when the component has nothing of its own in Go.
  """
  @spec reference(String.t(), [{atom(), map()}], String.t()) :: map() | nil
  def reference(component, functions, locale) do
    case read(component) do
      %{"parts" => [_ | _] = parts} = page ->
        known = Map.new(functions, fn {fun, info} -> {key(fun), info} end)

        %{
          parts: for(part <- parts, do: part(part, known[key(part["name"])], locale)),
          types: for(type <- page["types"], do: part(type, nil, locale)),
          funcs: for(f <- page["funcs"], do: %{name: f["name"], call: f["call"], doc: f["doc"]})
        }

      _ ->
        nil
    end
  end

  defp part(part, info, locale) do
    docs =
      for entry <- ((info && info.attrs) || []) ++ ((info && info.slots) || []),
          text = entry[:doc],
          is_binary(text) and same_in_go?(text),
          into: %{},
          do: {key(entry.name), text}

    %{
      name: part["name"],
      call: part["call"],
      doc: part["doc"],
      fields:
        for f <- part["fields"] do
          own = key(f["name"] |> String.split(".") |> List.last())
          %{name: f["name"], type: f["type"], doc: doc(f["doc"], docs[own], f, locale)}
        end
    }
  end

  # The names are written differently: `show_close` and `ShowClose`.
  defp key(name), do: name |> to_string() |> String.replace("_", "") |> String.downcase()

  # A text that speaks of events, of Elixir's values or of other attributes is
  # about LiveView.
  @elixir ~r/%|phx-|`:|~|\w_\w|LiveView|\bassigns?\b|`field`|`for`|`nil`|`true`|`false`|\{|\bfn\b|\/\d`|\b[Pp]atch|\bslot|\battribute|\b[Aa]s (?:on )?`|\b[Mm]aps?\b/
  defp same_in_go?(text), do: not (text =~ @elixir)

  defp doc(own, text, %{"name" => name}, locale) do
    texts = if locale == "sw", do: [text, own], else: [own, text]
    usual = usual(name)

    # The fields of Control are about the element, whatever the component.
    texts = if String.starts_with?(name, "Control."), do: [own, usual], else: texts ++ [usual]
    Enum.find(texts, "", &(&1 not in [nil, ""]))
  end

  # Fields that mean the same everywhere.
  defp usual("ID"), do: dgettext("docs", "The id of the element.")
  defp usual("Class"), do: dgettext("docs", "More classes. They win over its own.")
  defp usual("Attrs"), do: dgettext("docs", "More attributes of the element, such as `hx-get`.")

  defp usual("For"), do: dgettext("docs", "The `ID` of the component that this is a part of.")
  defp usual("Disabled"), do: usual("Control.Disabled")
  defp usual("Href"), do: dgettext("docs", "Where it leads.")

  defp usual("On" <> _),
    do: dgettext("docs", "What is done then, such as `moja.Post(\"/save\")`.")

  defp usual("Control.ID"),
    do: dgettext("docs", "The id of the control, which its label points to.")

  defp usual("Control.Name"), do: dgettext("docs", "The name of the field in the form.")
  defp usual("Control.Value"), do: dgettext("docs", "The value it shows.")
  defp usual("Control.Invalid"), do: dgettext("docs", "Whether the value is wrong.")
  defp usual("Control.Disabled"), do: dgettext("docs", "Whether it is switched off.")
  defp usual(_name), do: ""

  defp read(component) do
    with {:ok, text} <- File.read(path(component)), do: Jason.decode!(text), else: (_ -> nil)
  end

  defp path(component),
    do: Application.app_dir(:moja_ui_docs, "priv/go/#{Examples.normalize(component)}.json")
end
