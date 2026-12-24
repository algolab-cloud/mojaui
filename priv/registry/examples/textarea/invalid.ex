defmodule MojaUI.Examples.Textarea.Invalid do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Textarea

  def title, do: dgettext("examples", "Invalid")

  def description,
    do: dgettext("examples", "An error turns the border and says what is missing.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:errors, fn -> [dgettext("examples", "Tell us what happened.")] end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.field
        :let={c}
        id={"#{@id}-report"}
        label={dgettext("examples", "What happened?")}
        errors={@errors}
      >
        <.textarea {c} name="report" />
      </.field>
    </div>
    """
  end
end
