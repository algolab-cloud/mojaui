defmodule MojaUI.Examples.RichText.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.RichText

  alias MojaUI.RichText

  def title, do: dgettext("examples", "A text in a form")

  def description,
    do:
      dgettext(
        "examples",
        "Type / at the start of a line for the parts, or # and - as in Markdown. What you save shows below."
      )

  def mount(socket), do: {:ok, assign(socket, form: note(body()), saved: nil)}

  def handle_event("validate", %{"note" => params}, socket),
    do: {:noreply, assign(socket, :form, note(RichText.cast(params["body"])))}

  def handle_event("save", %{"note" => params}, socket) do
    body = RichText.cast(params["body"])
    {:noreply, assign(socket, form: note(body), saved: body)}
  end

  defp note(body), do: to_form(%{"body" => body}, as: "note", id: "rich-basic")

  defp body do
    %{
      "type" => "doc",
      "content" => [
        heading(dgettext("examples", "Before we open")),
        line([
          text(dgettext("examples", "The doors open at eight.") <> " "),
          text(dgettext("examples", "Everyone comes at half past seven."), ["bold"])
        ]),
        %{
          "type" => "taskList",
          "content" => [
            task(dgettext("examples", "Turn on the lights"), true),
            task(dgettext("examples", "Count the cash"), false)
          ]
        }
      ]
    }
  end

  defp heading(words),
    do: %{"type" => "heading", "attrs" => %{"level" => 2}, "content" => [text(words)]}

  defp line(content), do: %{"type" => "paragraph", "content" => content}

  defp task(words, done),
    do: %{
      "type" => "taskItem",
      "attrs" => %{"checked" => done},
      "content" => [line([text(words)])]
    }

  defp text(words, marks \\ []),
    do: %{"type" => "text", "text" => words, "marks" => for(mark <- marks, do: %{"type" => mark})}

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-2xl gap-6">
      <.form
        for={@form}
        phx-change="validate"
        phx-submit="save"
        phx-target={@myself}
        class="grid gap-4"
      >
        <.field :let={c} field={@form[:body]} label={dgettext("examples", "Note for the team")}>
          <.rich_text
            {c}
            placeholder={dgettext("examples", "Write something, or type / for the parts…")}
            content_class="min-h-48"
          />
        </.field>
        <.button type="submit" class="justify-self-start">{dgettext("examples", "Save")}</.button>
      </.form>
      <section
        :if={@saved}
        id={"#{@id}-saved"}
        aria-label={dgettext("examples", "Saved")}
        class="rounded-md border p-4"
      >
        <.rich_text_content value={@saved} />
      </section>
    </div>
    """
  end
end
