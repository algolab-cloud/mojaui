defmodule MojaUI.Examples.Field.Marks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Required, optional and a moving error")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "A mark beside the label, help above the control, and an error that opens under it."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "person") end)}
  end

  @impl true
  def handle_event("check", %{"person" => params}, socket) do
    errors =
      if String.trim(params["name"] || "") == "", do: [name: {"can't be blank", []}], else: []

    {:noreply, assign(socket, :form, to_form(params, as: "person", errors: errors))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.form
        for={@form}
        id={"#{@id}-form"}
        phx-change="check"
        phx-submit="check"
        phx-target={@myself}
        class="grid gap-6"
      >
        <.field
          :let={c}
          field={@form[:name]}
          label={dgettext("examples", "Name")}
          description={dgettext("examples", "As it is on your card.")}
          description_position="above"
          mark="required"
          animate
        >
          <.input {c} required />
        </.field>
        <.field
          :let={c}
          field={@form[:nickname]}
          label={dgettext("examples", "Nickname")}
          mark="optional"
        >
          <.input {c} />
        </.field>
      </.form>
    </div>
    """
  end
end
