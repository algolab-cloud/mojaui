defmodule MojaUI.Examples.SignUpCard.Loading do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SignUpCard

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "While the account is made")

  @impl true
  # It is on its way already.
  def handle_event("create", _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.sign_up_card
        id={"#{@id}-block"}
        class="min-h-160 rounded-xl"
        form={to_form(%{"name" => "Asha K.", "email" => "asha@example.com"}, as: "making")}
        on_submit="create"
        target={@myself}
        loading
        disabled
      >
        <:aside><.picture /></:aside>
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
