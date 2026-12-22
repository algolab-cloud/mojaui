defmodule MojaUI.Examples.SignUpSimple.Minimal do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignUpSimple

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Email only, with an error")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "short") end)
     |> assign_new(:error, fn -> nil end)}
  end

  @impl true
  def handle_event("check", %{"short" => params}, socket) do
    {:noreply, assign(socket, form: to_form(params, as: "short"))}
  end

  def handle_event("create", %{"short" => params}, socket) do
    error = dgettext("examples", "An account with this email already exists.")
    {:noreply, assign(socket, form: to_form(params, as: "short"), error: error)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_up_simple
        id={"#{@id}-block"}
        form={@form}
        on_change="check"
        on_submit="create"
        target={@myself}
        show_name={false}
        error={@error}
        description={dgettext("examples", "An account needs only an email and a password.")}
      />
    </div>
    """
  end
end
