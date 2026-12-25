defmodule MojaUI.Components.SignInCard do
  @moduledoc """
  A sign-in form and a picture together in one wide card, on a quiet page.

  A block. The form is `sign_in_simple` and the page `auth_page` of
  `sign_in_muted`; this block shares the card between the form and `:aside`. It
  signs nobody in.

      <.sign_in_card id="sign-in" form={@form} on_change="keep" on_submit="sign_in">
        <:aside>
          <img src={@picture} alt="" class="absolute inset-0 size-full object-cover" />
        </:aside>
      </.sign_in_card>

  It follows the width it is given: under 48rem the card holds the form alone
  and `:aside` is hidden, so say nothing there that the person must read.

  ## Keyboard

  Pattern: none

  No keys of its own. `Enter` in a field submits the form, and `input_otp` has
  its own keys.
  """
  use MojaUI.Component

  import MojaUI.Components.SignInMuted, only: [auth_page: 1]
  import MojaUI.Components.SignInSimple, only: [sign_in_simple: 1]

  @moja_ui_name "sign_in_card"

  # What goes on to `sign_in_simple` as it is.
  @passed ~w(id form step on_submit on_change target action trigger_action error loading disabled title description submit_label remember forgot_href code_length on_back logo providers footer)a

  attr :id, :string, required: true, doc: "Part ids are derived from it."

  attr :form, Phoenix.HTML.Form,
    required: true,
    doc: "Its fields are `email`, `password`, `remember` and `code`."

  attr :step, :string,
    default: "credentials",
    values: ~w(credentials code),
    doc: "`code` is the second step."

  attr :on_submit, :any,
    default: nil,
    doc: "An event name or a `%JS{}` for `phx-submit`. Required unless `action` is given."

  attr :on_change, :any,
    default: nil,
    doc: "An event name or a `%JS{}` for `phx-change`. Keeps what is typed."

  attr :target, :any, default: nil, doc: "`phx-target` for the events."

  attr :action, :string,
    default: nil,
    doc: "Where the browser posts the form, for a controller that sets the session."

  attr :trigger_action, :boolean,
    default: false,
    doc: "Posts the form to `action` now (`phx-trigger-action`)."

  attr :error, :string, default: nil, doc: "What went wrong with the whole attempt."
  attr :loading, :boolean, default: false, doc: "The button shows that the host is at work."
  attr :disabled, :boolean, default: false, doc: "Turns the whole form off."
  attr :title, :string, default: nil, doc: "Defaults to \"Sign in\"."
  attr :description, :string, default: nil, doc: "A line under the title."
  attr :submit_label, :string, default: nil, doc: "Defaults to \"Sign in\"."
  attr :remember, :boolean, default: true, doc: "Shows \"Keep me signed in\"."
  attr :forgot_href, :string, default: nil, doc: "Shows \"Forgot password?\", linking there."
  attr :code_length, :integer, default: 6, doc: "The digits of the second step's code."

  attr :on_back, :any,
    default: nil,
    doc: "Shows \"Back\" on the second step and sends this event."

  attr :aside_side, :string,
    default: "end",
    values: ~w(start end),
    doc: "The side `:aside` is on. `start` is the left in left-to-right text."

  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :aside, doc: "A picture or a few words. Hidden where the block is narrower than 48rem."
  slot :logo, doc: "A mark above the title."
  slot :providers, doc: "Other ways to sign in, under the form, after \"or\"."
  slot :footer, doc: "A last line in the card, such as a link to sign up."
  slot :note, doc: "The small print under the card."

  def sign_in_card(assigns) do
    assigns = assign(assigns, :passed, Map.take(assigns, @passed))

    ~H"""
    <.auth_page id={"#{@id}-page"} size="lg" note={@note} class={@class} {@rest}>
      <.card_halves aside={@aside} aside_side={@aside_side}>
        <.sign_in_simple {@passed} />
      </.card_halves>
    </.auth_page>
    """
  end

  @doc "The inside of a wide card: a form, and beside it a picture that fills its half."
  attr :aside, :list, default: [], doc: "The block's `:aside` slot."
  attr :aside_side, :string, default: "end", values: ~w(start end)
  slot :inner_block, required: true

  def card_halves(assigns) do
    ~H"""
    <div class={["grid overflow-hidden rounded-xl", @aside != [] && "@3xl:grid-cols-2"]}>
      <div class="flex items-center p-6 @3xl:min-h-128 @3xl:p-10">{render_slot(@inner_block)}</div>
      <div
        :if={@aside != []}
        data-slot="auth-aside"
        class={[
          "relative hidden flex-col justify-end gap-3 overflow-hidden bg-muted p-8 @3xl:flex",
          if(@aside_side == "start", do: "border-e @3xl:order-first", else: "border-s")
        ]}
      >
        {render_slot(@aside)}
      </div>
    </div>
    """
  end
end
