defmodule MojaUI.Examples.Input.Invalid do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Invalid")

  def description,
    do:
      dgettext(
        "examples",
        "An error turns the border to the danger colour and is read out with the input."
      )

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:errors, fn ->
       [dgettext("examples", "Enter an address like name@example.com.")]
     end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.field :let={c} id={"#{@id}-email"} label={dgettext("examples", "Email")} errors={@errors}>
        <.input {c} name="email" type="email" value="name@" />
      </.field>
    </div>
    """
  end
end
