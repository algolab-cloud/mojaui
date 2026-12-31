defmodule MojaUI.Examples.RichText.Comment do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.RichText

  alias MojaUI.RichText

  def title, do: dgettext("examples", "A comment")

  def description,
    do:
      dgettext(
        "examples",
        "A few tools and a limit. What is not in the toolbar cannot be typed or pasted either."
      )

  def mount(socket) do
    first = RichText.from_text(dgettext("examples", "The new shelves came this morning."))
    {:ok, assign(socket, comments: [{1, first}])}
  end

  def handle_event("send", %{"body" => body}, socket) do
    if RichText.empty?(body) do
      {:noreply, socket}
    else
      comments = socket.assigns.comments
      comments = comments ++ [{length(comments) + 1, RichText.cast(body)}]

      {:noreply,
       socket |> assign(:comments, comments) |> RichText.put("#{socket.assigns.id}-body", nil)}
    end
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-lg gap-4">
      <ul id={"#{@id}-list"} aria-label={dgettext("examples", "Comments")} class="grid gap-2">
        <li :for={{n, body} <- @comments} id={"#{@id}-#{n}"} class="rounded-md bg-muted px-3 py-2">
          <.rich_text_content value={body} />
        </li>
      </ul>
      <form id={"#{@id}-form"} phx-submit="send" phx-target={@myself}>
        <.rich_text
          id={"#{@id}-body"}
          name="body"
          label={dgettext("examples", "Comment")}
          placeholder={dgettext("examples", "Write a comment…")}
          tools={~w(bold italic link | bullets)}
          slash={false}
          limit={200}
          counter
          content_class="min-h-20"
        >
          <:actions>
            <.button type="submit" size="sm">{dgettext("examples", "Send")}</.button>
          </:actions>
        </.rich_text>
      </form>
    </div>
    """
  end
end
