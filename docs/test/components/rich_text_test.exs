defmodule MojaUIDocs.Components.RichTextTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.{Field, RichText}

  @doc_with_link %{
    "type" => "doc",
    "content" => [
      %{
        "type" => "paragraph",
        "content" => [
          %{"type" => "text", "text" => "Hello ", "marks" => [%{"type" => "bold"}]},
          %{"type" => "text", "text" => "<b>you</b>"}
        ]
      }
    ]
  }

  defp editor(extra) do
    assigns = %{extra: Keyword.merge([id: "note", name: "note"], extra)}

    rendered_to_string(~H"""
    <RichText.rich_text {@extra} />
    """)
  end

  defp tools(html) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("[role=toolbar] :is(button[data-tool], select[data-block])")
    |> Enum.map(&(LazyHTML.attribute(&1, "data-tool") |> List.first() || "block"))
  end

  test "the text is on the page before the editor is, and the form has the document" do
    html = editor(value: @doc_with_link)
    assert html =~ "<strong>Hello </strong>&lt;b&gt;you&lt;/b&gt;"
    value = attr_of(html, "#note-value", "value")
    assert Phoenix.json_library().decode!(value) == @doc_with_link
    assert attr_of(html, "#note-value", "name") == "note"
    assert attr_of(html, "#note-box", "phx-update") == "ignore"
  end

  test "a value that is no document, or an empty one, sends an empty text" do
    for value <- [nil, "", "<script>", %{"type" => "doc", "content" => []}] do
      assert attr_of(editor(value: value), "#note-value", "value") == ""
    end
  end

  test "the toolbar has the tools of the list, in its order, each with a name" do
    html = editor(tools: ~w(italic bold | block | link))
    assert tools(html) == ~w(italic bold block link)

    for name <- ~w(italic bold link),
        do: assert(attr_of(html, "#note-tool-#{name}", "aria-label"))

    assert attr_of(html, "#note-toolbar", "aria-controls") == "note-text"
    assert attr_of(html, "#note", "data-parts") == "italic bold h1 h2 h3 link slash"
    # what is not a tool is not after "/" either
    refute html =~ ~s(id="note-slash-table")
    refute html =~ ~s(id="note-table")
  end

  test "no toolbar, no parts and no people when they are not asked for" do
    html = editor(toolbar: "none", slash: false)
    refute html =~ ~s(role="toolbar")
    refute html =~ ~s(role="listbox")
    refute html =~ ~s(role="status")
  end

  test "a tool that is not known says which there are" do
    assert_raise ArgumentError, ~r/no tool "blod"; use some of .*bold/, fn ->
      editor(tools: ["blod"])
    end
  end

  test "people come as data for the list, or by an event" do
    html = editor(mentions: [%{id: 7, label: "Amina", description: "Shop"}])

    assert Phoenix.json_library().decode!(attr_of(html, "#note", "data-people")) == [
             %{"id" => "7", "label" => "Amina", "description" => "Shop"}
           ]

    assert attr_of(html, "#note", "data-parts") =~ "mention"
    refute attr_of(html, "#note", "data-ask-people")
    assert attr_of(editor(on_mention: "people"), "#note", "data-ask-people") =~ "people"
  end

  test "in a field: the label, the help and the errors go to the text" do
    form =
      to_form(%{"body" => ""},
        as: "user",
        errors: [body: {"can't be blank", []}],
        action: :insert
      )

    assigns = %{form: form}

    html =
      rendered_to_string(~H"""
      <Field.field :let={c} field={@form[:body]} label="Body" description="In short.">
        <RichText.rich_text {c} />
      </Field.field>
      """)

    assert attr_of(html, "#user_body-value", "name") == "user[body]"
    assert attr_of(html, "#user_body", "data-invalid") == "true"
    assert attr_of(html, "#user_body", "data-describedby") =~ "user_body"
    refute attr_of(html, "#user_body", "aria-describedby")
  end

  test "disabled: the field is not sent and no tool can be pressed" do
    html = editor(disabled: true, tools: ~w(block bold))
    assert attr_of(html, "#note-value", "disabled")
    assert attr_of(html, "#note-tool-bold", "disabled")
    assert attr_of(html, "#note-block", "disabled")
  end

  test "shows a document without a hook, and the slot in place of nothing" do
    assigns = %{doc: @doc_with_link}

    html =
      rendered_to_string(~H"""
      <RichText.rich_text_content value={@doc}>Nothing yet</RichText.rich_text_content>
      """)

    assert html =~ "<strong>Hello </strong>&lt;b&gt;you&lt;/b&gt;"
    refute html =~ "phx-hook"
    refute html =~ "Nothing yet"

    assert rendered_to_string(~H"""
           <RichText.rich_text_content value={nil}>Nothing yet</RichText.rich_text_content>
           """) =~ "Nothing yet"
  end
end
