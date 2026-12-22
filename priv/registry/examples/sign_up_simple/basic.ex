defmodule MojaUI.Examples.SignUpSimple.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignUpSimple

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Name, email and password")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "account") end)
     |> assign_new(:done, fn -> false end)}
  end

  @impl true
  def handle_event("check", %{"account" => params}, socket) do
    {:noreply, assign(socket, form: form_of(params), done: false)}
  end

  def handle_event("create", %{"account" => params}, socket) do
    # An example only: a host makes the account here.
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)
    form = form_of(params)
    {:noreply, assign(socket, form: form, done: form.errors == [])}
  end

  defp form_of(params), do: to_form(params, as: "account", errors: errors(params))

  defp errors(params) do
    errors =
      if String.length(params["password"] || "") < 8,
        do: [password: {"should be at least %{count} character(s)", [count: 8]}],
        else: []

    errors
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
        password_hint={dgettext("examples", "At least 8 characters.")}
      />
      <p :if={@done} id={"#{@id}-done"} role="status" class="mt-4 text-center text-sm font-medium">
        {dgettext("examples", "That is where the host makes the account.")}
      </p>
    </div>
    """
  end
end
