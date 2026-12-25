defmodule MojaUI.Examples.SignUpEmail.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignUpEmail
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Only an email")

  @impl true
  def update(%{wait: seconds}, socket), do: {:ok, wait(socket, seconds)}

  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "signup") end)
     |> assign_new(:step, fn -> "email" end)
     |> assign_new(:seconds, fn -> 0 end)}
  end

  @impl true
  def handle_event("change", %{"signup" => params}, socket),
    do: {:noreply, assign(socket, form: to_form(params, as: "signup"))}

  def handle_event("send", %{"signup" => params}, socket) do
    # An example only: a host sends the link here.
    {:noreply, socket |> assign(form: to_form(params, as: "signup"), step: "sent") |> wait(30)}
  end

  def handle_event("send_again", _params, socket), do: {:noreply, wait(socket, 30)}
  def handle_event("back", _params, socket), do: {:noreply, assign(socket, step: "email")}

  # Counts down until another one may be sent.
  defp wait(socket, seconds) do
    if seconds > 0 and seconds != socket.assigns[:seconds] do
      send_update_after(__MODULE__, [id: socket.assigns.id, wait: seconds - 1], 1000)
    end

    assign(socket, seconds: seconds)
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_up_email
        id={"#{@id}-block"}
        form={@form}
        step={@step}
        on_change="change"
        on_submit="send"
        on_resend="send_again"
        resend_in={@seconds}
        on_back="back"
        target={@myself}
        description={dgettext("examples", "Start with your email. The rest comes later.")}
      >
        <:logo>
          <span class="flex size-9 items-center justify-center rounded-md bg-primary text-primary-foreground">
            <.icon name="shopping-cart" />
          </span>
        </:logo><:note>
          {dgettext("examples", "By going on you accept the")}
          <.link href="#terms">{dgettext("examples", "terms of use")}</.link>.
        </:note>
      </.sign_up_email>
    </div>
    """
  end
end
