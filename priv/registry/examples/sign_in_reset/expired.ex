defmodule MojaUI.Examples.SignInReset.Expired do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInReset
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A link that no longer works")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "expired") end)
     |> assign_new(:step, fn -> "expired" end)}
  end

  @impl true
  def handle_event("change", %{"expired" => params}, socket),
    do: {:noreply, assign(socket, form: form_of(params))}

  # An example only: a host sends the link, and saves the new password.
  def handle_event("next", %{"expired" => params}, %{assigns: %{step: "ask"}} = socket),
    do: {:noreply, assign(socket, form: form_of(params), step: "sent")}

  def handle_event("next", %{"expired" => params}, socket) do
    form = form_of(Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end))
    {:noreply, assign(socket, form: form, step: if(form.errors == [], do: "done", else: "new"))}
  end

  def handle_event("again", _params, socket), do: {:noreply, assign(socket, step: "sent")}
  def handle_event("restart", _params, socket), do: {:noreply, assign(socket, step: "ask")}

  defp form_of(params), do: to_form(params, as: "expired", errors: errors(params))

  defp errors(%{"password" => password} = params) do
    cond do
      String.length(password) < 12 ->
        [password: {"should be at least %{count} character(s)", [count: 12]}]

      password != params["password_confirmation"] ->
        [password_confirmation: {dgettext("examples", "The two are not the same."), []}]

      true ->
        []
    end
  end

  defp errors(_params), do: []

  # 0 to 4. A host may ask a library that knows the common passwords.
  defp strength(password) do
    Enum.count(
      [
        String.length(password) >= 12,
        String.length(password) >= 16,
        password =~ ~r/[^a-z]/,
        password =~ ~r/[A-Z]/ and password =~ ~r/[0-9]/
      ],
      & &1
    )
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_in_reset
        id={"#{@id}-block"}
        class="min-h-160 rounded-xl"
        form={@form}
        step={@step}
        strength={strength(@form[:password].value || "")}
        password_hint={dgettext("examples", "At least 12 characters.")}
        on_change="change"
        on_submit="next"
        on_resend="again"
        on_restart="restart"
        sign_in_href="#sign-in"
        target={@myself}
      >
        <:logo>
          <span class="flex size-7 items-center justify-center rounded-md bg-primary text-primary-foreground">
            <.icon name="shopping-cart" />
          </span>
          {dgettext("examples", "Your app")}
        </:logo>
      </.sign_in_reset>
    </div>
    """
  end
end
