defmodule MojaUI.Examples.SignInCard.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignInCard

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A form and a picture")

  @impl true
  def mount(socket),
    do: {:ok, assign(socket, tick: 0, form: to_form(%{}, as: "card"), error: nil, done: false)}

  @impl true
  # Keeps what is typed through a patch and a reconnect.
  def handle_event("change", %{"card" => params}, socket),
    do: {:noreply, assign(socket, form: to_form(params, as: "card"))}

  def handle_event("sign_in", %{"card" => params}, socket) do
    # An example only: a host checks the email and the password here.
    wrong? = String.length(params["password"] || "") < 8

    {:noreply,
     assign(socket,
       form: to_form(params, as: "card"),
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
        description={dgettext("examples", "Good to see you again.")}
      >
        <:aside><.picture /></:aside><:footer>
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
      </.sign_in_card>
    </div>
    """
  end

  # Your own picture goes here. This one is drawn, so it follows the theme.
  defp picture(assigns) do
    ~H"""
    <svg
      viewBox="0 0 400 560"
      preserveAspectRatio="xMidYMax slice"
      aria-hidden="true"
      class="absolute inset-0 size-full"
    >
      <circle cx="285" cy="170" r="58" class="fill-primary/25" />
      <path d="M0 330 Q90 250 190 310 T400 270 V560 H0Z" class="fill-primary/15" />
      <path d="M0 400 Q120 320 230 390 T400 350 V560 H0Z" class="fill-primary/30" />
      <path d="M0 480 Q140 410 260 465 T400 440 V560 H0Z" class="fill-primary/60" />
      <path
        d="M92 452 V398 M92 398 q-26 -16 -44 2 M92 398 q26 -16 44 2 M92 398 q-14 -30 -34 -28 M92 398 q14 -30 34 -28"
        class="fill-none stroke-primary/70"
        stroke-width="5"
        stroke-linecap="round"
      />
    </svg>
    """
  end
end
