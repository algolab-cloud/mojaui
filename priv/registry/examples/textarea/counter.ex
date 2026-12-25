defmodule MojaUI.Examples.Textarea.Counter do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Textarea

  def title, do: dgettext("examples", "With a counter")

  def description,
    do: dgettext("examples", "The server counts the characters as you type.")

  @limit 120

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{"note" => ""}, as: "post") end)}
  end

  # The browser stops typing at `maxlength`; the server counts what was typed,
  # because a counter has to be rendered from something.
  @impl true
  def handle_event("change", %{"post" => params}, socket) do
    {:noreply, assign(socket, :form, to_form(params, as: "post"))}
  end

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        limit: @limit,
        count: String.length(to_string(assigns.form[:note].value || ""))
      )

    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.form
        for={@form}
        id={"#{@id}-form"}
        phx-change="change"
        phx-target={@myself}
        class="grid gap-2"
      >
        <.field
          :let={c}
          field={@form[:note]}
          label={dgettext("examples", "Note")}
          description={dgettext("examples", "A short note for your team.")}
        >
          <.textarea {c} maxlength={@limit} placeholder={dgettext("examples", "Write a note.")} />
        </.field>
        <p id={"#{@id}-count"} class="text-end text-sm text-muted-foreground tabular-nums">
          {dgettext("examples", "%{count} of %{limit} characters", count: @count, limit: @limit)}
        </p>
      </.form>
    </div>
    """
  end
end
