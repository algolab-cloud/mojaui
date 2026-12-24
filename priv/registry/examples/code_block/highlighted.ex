defmodule MojaUI.Examples.CodeBlock.Highlighted do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Highlighted on the server")

  def description,
    do:
      dgettext(
        "examples",
        "`highlight` colours the code on the server, with no highlighter in the browser."
      )

  @code """
  def total(items) do
    # add up the prices
    Enum.reduce(items, 0, fn item, sum -> sum + item.price end)
  end
  """

  # The host's own highlighter: any function from code and language to lines
  # of `{class, text}` tokens. This one only knows a few Elixir words.
  def highlight(code, _language) do
    for line <- String.split(code, "\n") do
      case String.split(line, "#", parts: 2) do
        [code, comment] -> tokens(code) ++ [{"text-muted-foreground italic", "#" <> comment}]
        [code] -> tokens(code)
      end
    end
  end

  defp tokens(text) do
    ~r/\b(def|do|end|fn)\b|[^\w]+|\w+/
    |> Regex.scan(text)
    |> Enum.map(fn
      [word, _keyword] -> {"font-semibold text-primary", word}
      [other] -> {nil, other}
    end)
  end

  def render(assigns) do
    assigns = assign(assigns, :code, String.trim_trailing(@code))

    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.code_block
        id={"#{@id}-block"}
        code={@code}
        language="elixir"
        title="cart.ex"
        line_numbers
        highlight={&highlight/2}
      />
    </div>
    """
  end
end
