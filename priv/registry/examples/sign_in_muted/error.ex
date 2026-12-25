defmodule MojaUI.Examples.SignInMuted.Error do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInMuted
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A wrong password")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_in_muted
        id={"#{@id}-block"}
        class="min-h-160 rounded-xl"
        form={to_form(%{"email" => "asha@example.com"}, as: "wrong")}
        on_submit="sign_in"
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
