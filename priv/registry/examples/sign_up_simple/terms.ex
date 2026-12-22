defmodule MojaUI.Examples.SignUpSimple.Terms do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.SignUpSimple

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "With terms and another way in")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "terms_account") end)
     |> assign_new(:done, fn -> false end)}
  end

  @impl true
  def handle_event("check", %{"terms_account" => params}, socket) do
    {:noreply, assign(socket, form: form_of(params), done: false)}
  end

  def handle_event("create", %{"terms_account" => params}, socket) do
    # An example only: a host makes the account here.
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)
    form = form_of(params)
    {:noreply, assign(socket, form: form, done: form.errors == [])}
  end

  defp form_of(params), do: to_form(params, as: "terms_account", errors: errors(params))

  defp errors(params) do
    errors =
      if String.length(params["password"] || "") < 8,
        do: [password: {"should be at least %{count} character(s)", [count: 8]}],
        else: []

    if params["terms"] != "true",
      do: errors ++ [terms: {dgettext("examples", "Tick this box to go on."), []}],
      else: errors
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
        terms={dgettext("examples", "I accept the terms of use")}
        terms_href="#terms"
      >
        <:logo>
          <span class="flex size-9 items-center justify-center rounded-md bg-primary text-primary-foreground">
            <.icon name="check" />
          </span>
        </:logo>
        <:providers>
          <.button variant="outline" class="max-sm:h-10">
            <.icon name="mail" />{dgettext("examples", "Email me a sign-up link")}
          </.button>
        </:providers>
        <:footer>
          {dgettext("examples", "Already have an account?")}
          <.link
            href="#sign-in"
            class="rounded-md font-medium text-link underline-offset-4 hover:underline"
          >
            {dgettext("examples", "Sign in")}
          </.link>
        </:footer>
      </.sign_up_simple>
      <p :if={@done} id={"#{@id}-done"} role="status" class="mt-4 text-center text-sm font-medium">
        {dgettext("examples", "That is where the host makes the account.")}
      </p>
    </div>
    """
  end
end
