defmodule MojaUI.Examples.SignInEmail.Sent do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInEmail

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "After the link is sent")

  @impl true
  # An example only: a host sends the link again, or shows the form.
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_in_email
        id={"#{@id}-block"}
        form={to_form(%{"email" => "asha@example.com"}, as: "sent")}
        step="sent"
        on_submit="send"
        on_resend="send_again"
        on_back="back"
        target={@myself}
      >
      </.sign_in_email>
    </div>
    """
  end
end
