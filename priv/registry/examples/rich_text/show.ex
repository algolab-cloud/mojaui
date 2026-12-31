defmodule MojaUI.Examples.RichText.Show do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RichText

  def title, do: dgettext("examples", "Only shown")

  def description,
    do:
      dgettext(
        "examples",
        "`rich_text_content` writes the tags on the server: it needs no JavaScript and escapes every text."
      )

  defp body do
    %{
      "type" => "doc",
      "content" => [
        node("heading", [text(dgettext("examples", "Delivery"))], %{"level" => 2}),
        node("paragraph", [
          text(dgettext("examples", "The lorry leaves at noon.") <> " "),
          text(dgettext("examples", "Load it before."), [%{"type" => "highlight"}])
        ]),
        node("orderedList", [
          item(dgettext("examples", "Check the list")),
          item(dgettext("examples", "Weigh the sacks")),
          item(dgettext("examples", "Close the doors"))
        ]),
        node("blockquote", [
          node("paragraph", [text(dgettext("examples", "A sack that is open does not travel."))])
        ]),
        node("table", [
          node("tableRow", [
            cell("tableHeader", dgettext("examples", "Item")),
            cell("tableHeader", dgettext("examples", "Quantity"))
          ]),
          node("tableRow", [
            cell("tableCell", dgettext("examples", "Rice")),
            cell("tableCell", "24")
          ]),
          node("tableRow", [
            cell("tableCell", dgettext("examples", "Beans")),
            cell("tableCell", "12")
          ])
        ])
      ]
    }
  end

  defp node(type, content, attrs \\ %{}),
    do: %{"type" => type, "attrs" => attrs, "content" => content}

  defp item(words), do: node("listItem", [node("paragraph", [text(words)])])
  defp cell(type, words), do: node(type, [node("paragraph", [text(words)])])
  defp text(words, marks \\ []), do: %{"type" => "text", "text" => words, "marks" => marks}

  def render(assigns) do
    assigns = assign(assigns, :body, body())

    ~H"""
    <article id={@id} class="w-full max-w-lg">
      <.rich_text_content value={@body} />
    </article>
    """
  end
end
