defmodule MojaUI.Examples.SignInMuted.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInMuted
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Other ways in first")

  @impl true
  def mount(socket),
    do: {:ok, assign(socket, tick: 0, form: to_form(%{}, as: "muted"), error: nil, done: false)}

  @impl true
  # Keeps what is typed through a patch and a reconnect.
  def handle_event("change", %{"muted" => params}, socket),
    do: {:noreply, assign(socket, form: to_form(params, as: "muted"))}

  def handle_event("sign_in", %{"muted" => params}, socket) do
    # An example only: a host checks the email and the password here.
    wrong? = String.length(params["password"] || "") < 8

    {:noreply,
     assign(socket,
       form: to_form(params, as: "muted"),
       error: if(wrong?, do: dgettext("examples", "Wrong email or password.")),
       done: !wrong?
     )}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_in_muted
        id={"#{@id}-block"}
        class="min-h-160 rounded-xl"
        form={@form}
        error={@error}
        on_change="change"
        on_submit="sign_in"
        target={@myself}
        forgot_href="#forgot"
        remember={false}
      >
        <:logo>
          <span class="flex size-7 items-center justify-center rounded-md bg-primary text-primary-foreground">
            <.icon name="shopping-cart" />
          </span>
          {dgettext("examples", "Your app")}
        </:logo><:providers>
          <.button variant="outline" class="max-sm:h-10">
            <.icon name="phone" />{dgettext("examples", "Continue with your phone")}
          </.button>
          <.button variant="outline" class="max-sm:h-10">
            <.icon name="mail" />{dgettext("examples", "Continue with your email")}
          </.button>
        </:providers><:footer>
          <span :if={@done} id={"#{@id}-done"} role="status" class="font-medium text-foreground">
            {dgettext("examples", "That is where the host signs the person in.")}
          </span>
          <span :if={!@done}>
            {dgettext("examples", "No account yet?")}
            <.link
              href="#sign-up"
              class="rounded-md font-medium text-link underline-offset-4 hover:underline"
            >
              {dgettext("examples", "Create one")}
            </.link>
          </span>
        </:footer><:note>
          {dgettext("examples", "By going on you accept the")}
          <.link href="#terms">{dgettext("examples", "terms of use")}</.link>.
        </:note>
      </.sign_in_muted>
    </div>
    """
  end
end
