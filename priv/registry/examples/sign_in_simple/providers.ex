defmodule MojaUI.Examples.SignInSimple.Providers do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.SignInSimple

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Other ways to sign in")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> to_form(%{}, as: "other") end)
     |> assign_new(:error, fn -> nil end)
     |> assign_new(:done, fn -> false end)}
  end

  @impl true
  def handle_event("change", %{"other" => params}, socket) do
    # Keeps what is typed through a patch and a reconnect.
    {:noreply, assign(socket, form: to_form(params, as: "other"))}
  end

  def handle_event("sign_in", %{"other" => params}, socket) do
    # An example only: a host checks the email and the password here.
    form = to_form(params, as: "other")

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
        on_change="change"
        on_submit="sign_in"
        target={@myself}
        remember={false}
        forgot_href="#forgot"
      >
        <:logo>
          <span class="flex size-9 items-center justify-center rounded-md bg-primary text-primary-foreground">
            <.icon name="check" />
          </span>
        </:logo>
        <:providers>
          <.button variant="outline" class="max-sm:h-10">
            <.icon name="mail" />{dgettext("examples", "Email me a sign-in link")}
          </.button>
        </:providers>
        <:footer>
          {dgettext("examples", "No account yet?")}
          <.link
            href="#sign-up"
            class="rounded-md font-medium text-link underline-offset-4 hover:underline"
          >
            {dgettext("examples", "Create one")}
          </.link>
        </:footer>
      </.sign_in_simple>
      <p :if={@done} id={"#{@id}-done"} role="status" class="mt-4 text-center text-sm font-medium">
        {dgettext("examples", "That is where the host signs the person in.")}
      </p>
    </div>
    """
  end
end
