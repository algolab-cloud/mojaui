defmodule MojaUI.Examples.SignInCode.Error do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInCode

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A wrong code")

  @impl true
  # An example only: a host checks the code, sends another or goes back.
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_in_code
        id={"#{@id}-block"}
        class="min-h-160 rounded-xl"
        form={to_form(%{"code" => ""}, as: "wrong")}
        length={4}
        destination="a•••@example.com"
        error={dgettext("examples", "That code is wrong. Try again.")}
        on_submit="check"
        on_resend="send"
        on_back="back"
        target={@myself}
      >
      </.sign_in_code>
    </div>
    """
  end
end
