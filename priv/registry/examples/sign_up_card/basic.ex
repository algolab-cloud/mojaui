defmodule MojaUI.Examples.SignUpCard.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignUpCard

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A form and a picture")

  @impl true
  def mount(socket),
    do: {:ok, assign(socket, tick: 0, form: to_form(%{}, as: "account"), done: false)}

  @impl true
  def handle_event("check", %{"account" => params}, socket),
    do: {:noreply, assign(socket, form: form_of(params), done: false)}

  def handle_event("create", %{"account" => params}, socket) do
    # An example only: a host makes the account here.
    form = form_of(Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end))
    {:noreply, assign(socket, form: form, done: form.errors == [])}
  end

  defp form_of(params), do: to_form(params, as: "account", errors: errors(params))

  defp errors(params) do
    cond do
      String.length(params["password"] || "") < 12 ->
        [password: {"should be at least %{count} character(s)", [count: 12]}]

      params["password_confirmation"] != params["password"] ->
        [password_confirmation: {dgettext("examples", "The two are not the same."), []}]

      true ->
        []
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_up_card
        id={"#{@id}-block"}
        class="min-h-160 rounded-xl"
        form={@form}
        on_change="check"
        on_submit="create"
        confirm
        password_hint={dgettext("examples", "At least 12 characters.")}
        target={@myself}
      >
        <:aside><.picture /></:aside><:footer>
          <span :if={@done} id={"#{@id}-done"} role="status" class="font-medium text-foreground">
            {dgettext("examples", "That is where the host makes the account.")}
          </span>
          <span :if={!@done}>
            {dgettext("examples", "Already have an account?")}
            <.link
              href="#sign-in"
              class="rounded-md font-medium text-link underline-offset-4 hover:underline"
            >
              {dgettext("examples", "Sign in")}
            </.link>
          </span>
        </:footer><:note>
          {dgettext("examples", "By going on you accept the")}
          <.link href="#terms">{dgettext("examples", "terms of use")}</.link>.
        </:note>
      </.sign_up_card>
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
