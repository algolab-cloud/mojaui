defmodule MojaUI.Examples.SignUpEmail.Taken do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignUpEmail
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Something went wrong")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_up_email
        id={"#{@id}-block"}
        form={to_form(%{"email" => "asha@"}, as: "wrong")}
        on_submit="send"
        error={dgettext("examples", "That is not a whole email address.")}
      >
        <:logo>
          <span class="flex size-9 items-center justify-center rounded-md bg-primary text-primary-foreground">
            <.icon name="shopping-cart" />
          </span>
        </:logo>
      </.sign_up_email>
    </div>
    """
  end
end
