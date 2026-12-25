defmodule MojaUI.Examples.PromptInput.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.PromptInput

  @limit 80

  def title, do: dgettext("examples", "A form field with a limit")

  def description,
    do:
      dgettext(
        "examples",
        "`field` gives the name and the errors. The server counts as you write."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, form: ask_form(%{}), sent: false)}

  defp ask_form(params) do
    errors =
      if String.length(params["question"] || "") > @limit,
        do: [question: {"too long", []}],
        else: []

    to_form(params, as: :chat, errors: errors)
  end

  @impl true
  def handle_event("change", %{"chat" => params}, socket),
    do: {:noreply, assign(socket, form: ask_form(params), sent: false)}

  def handle_event("ask", %{"chat" => params}, socket) do
    case ask_form(params) do
      %{errors: []} -> {:noreply, assign(socket, form: ask_form(%{}), sent: true)}
      form -> {:noreply, assign(socket, form: form)}
    end
  end

  @impl true
  def render(assigns) do
    text = assigns.form[:question].value || ""
    assigns = assign(assigns, left: @limit - String.length(text))

    ~H"""
    <div id={@id} class="grid w-full max-w-lg gap-2">
      <.prompt_input
        id={"#{@id}-ask"}
        field={@form[:question]}
        on_submit="ask"
        on_change="change"
        target={@myself}
        placeholder={dgettext("examples", "A short question")}
      />
      <p
        id={"#{@id}-left"}
        role="status"
        class={["text-sm", if(@left < 0, do: "text-destructive", else: "text-muted-foreground")]}
      >
        {cond do
          @sent -> dgettext("examples", "Sent.")
          @left < 0 -> dgettext("examples", "Too long by %{count}", count: -@left)
          @left <= 20 -> dgettext("examples", "%{count} left", count: @left)
          true -> dgettext("examples", "Up to 80 characters")
        end}
      </p>
    </div>
    """
  end
end
