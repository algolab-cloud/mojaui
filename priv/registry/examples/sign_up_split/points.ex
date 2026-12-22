defmodule MojaUI.Examples.SignUpSplit.Points do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.SignUpSplit

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A list beside the form")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "points") end)
     |> assign_new(:done, fn -> false end)}
  end

  @impl true
  def handle_event("check", %{"points" => params}, socket) do
    {:noreply, assign(socket, form: form_of(params), done: false)}
  end

  def handle_event("create", %{"points" => params}, socket) do
    # An example only: a host makes the account here.
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)
    form = form_of(params)
    {:noreply, assign(socket, form: form, done: form.errors == [])}
  end

  defp form_of(params), do: to_form(params, as: "points", errors: errors(params))

  defp errors(params) do
    errors =
      if String.length(params["password"] || "") < 8,
        do: [password: {"should be at least %{count} character(s)", [count: 8]}],
        else: []

    if params["terms"] != "true",
      do: errors ++ [terms: {dgettext("examples", "Tick this box to go on."), []}],
      else: errors
  end

  defp points do
    [
      dgettext("examples", "Send an invoice in a minute"),
      dgettext("examples", "Remind late payers"),
      dgettext("examples", "Works on a phone")
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_up_split
        id={"#{@id}-block"}
        class="min-h-144"
        aside_side="end"
        form={@form}
        on_change="check"
        on_submit="create"
        target={@myself}
        password_hint={dgettext("examples", "At least 8 characters.")}
        terms={dgettext("examples", "I accept the terms of use")}
      >
        <:aside>
          <ul class="space-y-3 text-sm">
            <li :for={point <- points()} class="flex items-center gap-3">
              <.icon name="check" />{point}
            </li>
          </ul>
        </:aside>
      </.sign_up_split>
      <p :if={@done} id={"#{@id}-done"} role="status" class="mt-4 text-center text-sm font-medium">
        {dgettext("examples", "That is where the host makes the account.")}
      </p>
    </div>
    """
  end
end
