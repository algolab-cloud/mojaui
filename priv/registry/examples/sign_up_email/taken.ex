defmodule MojaUI.Examples.SignUpEmail.Taken do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignUpEmail
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Something went wrong")

  @impl true
  def mount(socket), do: {:ok, assign(socket, email: "asha@", error: true)}

  @impl true
  def handle_event("send", %{"wrong" => %{"email" => email}}, socket),
    do: {:noreply, assign(socket, email: email, error: not (email =~ ~r/^[^@\s]+@[^@\s]+\.\S+$/))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_up_email
        id={"#{@id}-block"}
        form={to_form(%{"email" => @email}, as: "wrong")}
        on_submit="send"
        target={@myself}
        error={if(@error, do: dgettext("examples", "That is not a whole email address."))}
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
