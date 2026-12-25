defmodule MojaUI.Examples.SignInCode.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInCode
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A code of six digits")

  @impl true
  def update(%{wait: seconds}, socket), do: {:ok, wait(socket, seconds)}

  def update(assigns, socket) do
    socket = assign(socket, assigns)

    if socket.assigns[:form],
      do: {:ok, socket},
      else: {:ok, socket |> assign(form: empty(), error: nil, done: false) |> wait(30)}
  end

  @impl true
  def handle_event("change", %{"check" => params}, socket),
    do: {:noreply, assign(socket, form: to_form(params, as: "check"))}

  def handle_event("check", %{"check" => %{"code" => code}}, socket) do
    # An example only: a host checks the code here. This one takes 123456.
    if code == "123456",
      do: {:noreply, assign(socket, error: nil, done: true)},
      else:
        {:noreply,
         assign(socket,
           form: empty(),
           error: dgettext("examples", "That code is wrong. Try again.")
         )}
  end

  def handle_event("send", _params, socket), do: {:noreply, wait(socket, 30)}

  defp empty, do: to_form(%{"code" => ""}, as: "check")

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
      <.sign_in_code
        id={"#{@id}-block"}
        class="min-h-160 rounded-xl"
        form={@form}
        groups={[3, 3]}
        destination="+255 ••• ••• 345"
        error={@error}
        on_change="change"
        on_submit="check"
        on_resend="send"
        resend_in={@seconds}
        target={@myself}
      >
        <:logo>
          <span class="flex size-7 items-center justify-center rounded-md bg-primary text-primary-foreground">
            <.icon name="shopping-cart" />
          </span>
          {dgettext("examples", "Your app")}
        </:logo><:note>
          <span :if={@done} id={"#{@id}-done"} role="status" class="font-medium text-foreground">
            {dgettext("examples", "That is where the host signs the person in.")}
          </span>
          <span :if={!@done}>{dgettext("examples", "In this example the code is 123456.")}</span>
        </:note>
      </.sign_in_code>
    </div>
    """
  end
end
