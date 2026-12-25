defmodule MojaUI.Examples.Switch.Invalid do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Switch

  def title, do: dgettext("examples", "Invalid")

  def description,
    do: dgettext("examples", "A required setting that is still off.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:errors, fn -> [dgettext("examples", "Turn this on to continue.")] end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.field
        :let={c}
        id={"#{@id}-terms"}
        label={dgettext("examples", "I accept the terms")}
        errors={@errors}
        orientation="horizontal"
      >
        <.switch {c} name="terms" />
      </.field>
    </div>
    """
  end
end
