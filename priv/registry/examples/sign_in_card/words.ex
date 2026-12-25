defmodule MojaUI.Examples.SignInCard.Words do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInCard

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Words in place of the picture")

  @impl true
  def mount(socket),
    do: {:ok, assign(socket, tick: 0, form: to_form(%{}, as: "words"), error: nil, done: false)}

  @impl true
  # Keeps what is typed through a patch and a reconnect.
  def handle_event("change", %{"words" => params}, socket),
    do: {:noreply, assign(socket, form: to_form(params, as: "words"))}

  def handle_event("sign_in", %{"words" => params}, socket) do
    # An example only: a host checks the email and the password here.
    wrong? = String.length(params["password"] || "") < 8

    {:noreply,
     assign(socket,
       form: to_form(params, as: "words"),
       error: if(wrong?, do: dgettext("examples", "Wrong email or password.")),
       done: !wrong?
     )}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_in_card
        id={"#{@id}-block"}
        class="min-h-160 rounded-xl"
        form={@form}
        error={@error}
        on_change="change"
        on_submit="sign_in"
        target={@myself}
        forgot_href="#forgot"
        aside_side="start"
        remember={false}
      >
        <:aside>
          <p class="text-xl font-semibold tracking-tight text-balance">
            {dgettext("examples", "Invoices, quotes and receipts in one place.")}
          </p>
          <p class="text-sm text-muted-foreground">
            {dgettext("examples", "See what is paid and what is still owed.")}
          </p>
        </:aside><:footer>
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
        </:footer>
      </.sign_in_card>
    </div>
    """
  end
end
