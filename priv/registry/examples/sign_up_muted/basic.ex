defmodule MojaUI.Examples.SignUpMuted.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignUpMuted
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "In a card on a quiet page")

  @impl true
  def mount(socket),
    do: {:ok, assign(socket, tick: 0, form: to_form(%{}, as: "account"), done: false)}

  @impl true
  def handle_event("check", %{"account" => params}, socket),
    do: {:noreply, assign(socket, form: form_of(params), done: false)}

  def handle_event("create", %{"account" => params}, socket) do
    # An example only: a host makes the account here.
    form = form_of(Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end))
    {:noreply, assign(socket, form: form, done: form.errors == [])}
  end

  defp form_of(params), do: to_form(params, as: "account", errors: errors(params))

  defp errors(params) do
    cond do
      String.length(params["password"] || "") < 12 ->
        [password: {"should be at least %{count} character(s)", [count: 12]}]

      params["password_confirmation"] != params["password"] ->
        [password_confirmation: {dgettext("examples", "The two are not the same."), []}]

      true ->
        []
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_up_muted
        id={"#{@id}-block"}
        class="min-h-160 rounded-xl"
        form={@form}
        on_change="check"
        on_submit="create"
        confirm
        password_hint={dgettext("examples", "At least 12 characters.")}
        target={@myself}
      >
        <:logo>
          <span class="flex size-7 items-center justify-center rounded-md bg-primary text-primary-foreground">
            <.icon name="shopping-cart" />
          </span>
          {dgettext("examples", "Your app")}
        </:logo><:footer>
          <span :if={@done} id={"#{@id}-done"} role="status" class="font-medium text-foreground">
            {dgettext("examples", "That is where the host makes the account.")}
          </span>
          <span :if={!@done}>
            {dgettext("examples", "Already have an account?")}
            <.link
              href="#sign-in"
              class="rounded-md font-medium text-link underline-offset-4 hover:underline"
            >
              {dgettext("examples", "Sign in")}
            </.link>
          </span>
        </:footer><:note>
          {dgettext("examples", "By going on you accept the")}
          <.link href="#terms">{dgettext("examples", "terms of use")}</.link>.
        </:note>
      </.sign_up_muted>
    </div>
    """
  end
end
