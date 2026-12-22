defmodule MojaUI.Examples.SignUpSplit.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignUpSplit

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Message and form")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "joined") end)
     |> assign_new(:done, fn -> false end)}
  end

  @impl true
  def handle_event("check", %{"joined" => params}, socket) do
    {:noreply, assign(socket, form: form_of(params), done: false)}
  end

  def handle_event("create", %{"joined" => params}, socket) do
    # An example only: a host makes the account here.
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)
    form = form_of(params)
    {:noreply, assign(socket, form: form, done: form.errors == [])}
  end

  defp form_of(params), do: to_form(params, as: "joined", errors: errors(params))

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
      <.sign_up_split
        id={"#{@id}-block"}
        class="min-h-144"
        form={@form}
        on_change="check"
        on_submit="create"
        target={@myself}
        password_hint={dgettext("examples", "At least 8 characters.")}
      >
        <:aside>
          <p class="text-2xl font-semibold tracking-tight">
            {dgettext("examples", "Invoices, quotes and receipts in one place.")}
          </p>
          <p class="text-sm text-muted-foreground">
            {dgettext("examples", "See what is paid and what is still owed.")}
          </p>
        </:aside>
      </.sign_up_split>
      <p :if={@done} id={"#{@id}-done"} role="status" class="mt-4 text-center text-sm font-medium">
        {dgettext("examples", "That is where the host makes the account.")}
      </p>
    </div>
    """
  end
end
