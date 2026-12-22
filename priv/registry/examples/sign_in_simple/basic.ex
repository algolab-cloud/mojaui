defmodule MojaUI.Examples.SignInSimple.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInSimple

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Email and password")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "basic") end)
     |> assign_new(:error, fn -> nil end)
     |> assign_new(:done, fn -> false end)}
  end

  @impl true
  def handle_event("change", %{"basic" => params}, socket) do
    # Keeps what is typed through a patch and a reconnect.
    {:noreply, assign(socket, form: to_form(params, as: "basic"))}
  end

  def handle_event("sign_in", %{"basic" => params}, socket) do
    # An example only: a host checks the email and the password here.
    form = to_form(params, as: "basic")

    if String.length(params["password"] || "") < 8 do
      {:noreply,
       assign(socket,
         form: form,
         done: false,
         error: dgettext("examples", "Wrong email or password.")
       )}
    else
      {:noreply, assign(socket, form: form, done: true, error: nil)}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_in_simple
        id={"#{@id}-block"}
        form={@form}
        error={@error}
        on_change="change"
        on_submit="sign_in"
        target={@myself}
        forgot_href="#forgot"
        description={dgettext("examples", "A password shorter than 8 characters is refused.")}
      />
      <p :if={@done} id={"#{@id}-done"} role="status" class="mt-4 text-center text-sm font-medium">
        {dgettext("examples", "That is where the host signs the person in.")}
      </p>
    </div>
    """
  end
end
