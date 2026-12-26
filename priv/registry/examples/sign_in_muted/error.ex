defmodule MojaUI.Examples.SignInMuted.Error do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInMuted
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A wrong password")

  @impl true
  def mount(socket), do: {:ok, assign(socket, :email, "asha@example.com")}

  @impl true
  # An example only: every password is wrong here.
  def handle_event("sign_in", %{"wrong" => %{"email" => email}}, socket),
    do: {:noreply, assign(socket, :email, email)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_in_muted
        id={"#{@id}-block"}
        class="min-h-160 rounded-xl"
        form={to_form(%{"email" => @email}, as: "wrong")}
        on_submit="sign_in"
        target={@myself}
        error={dgettext("examples", "Wrong email or password.")}
        forgot_href="#forgot"
      >
        <:logo>
          <span class="flex size-7 items-center justify-center rounded-md bg-primary text-primary-foreground">
            <.icon name="shopping-cart" />
          </span>
          {dgettext("examples", "Your app")}
        </:logo>
      </.sign_in_muted>
    </div>
    """
  end
end
