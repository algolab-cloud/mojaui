defmodule MojaUI.Components.SignInMuted do
  @moduledoc """
  A sign-in form in a card on a quiet page, with the other ways in first.

  A block. The form is `sign_in_simple`, with its attributes, events and second
  step; this block puts it in a card in the middle of a muted page, your logo
  over it and the small print under it. It signs nobody in.

      <.sign_in_muted id="sign-in" form={@form} on_change="keep" on_submit="sign_in">
        <:logo>Workspace</:logo>
        <:providers><.button variant="outline" href="/auth/one">Continue with …</.button></:providers>
        <:note>By signing in you accept our terms.</:note>
      </.sign_in_muted>

  `auth_page`, the page with the logo, the card and the small print, is for a
  form of your own too.

  ## Keyboard

  Pattern: none

  No keys of its own. `Enter` in a field submits the form, and `input_otp` has
  its own keys.
  """
  use MojaUI.Component

  import MojaUI.Components.SignInSimple, only: [sign_in_simple: 1]

  @moja_ui_name "sign_in_muted"

  # What goes on to `sign_in_simple` as it is.
  @passed ~w(id form step on_submit on_change target action trigger_action error loading disabled title description submit_label remember forgot_href code_length on_back providers_first providers footer)a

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

  attr :providers_first, :boolean,
    default: true,
    doc: "Puts `:providers` over the form, with \"or\" between them."

  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :logo, doc: "Your mark and name, over the card."
  slot :providers, doc: "Other ways to sign in."
  slot :footer, doc: "A last line in the card, such as a link to sign up."
  slot :note, doc: "The small print under the card."

  def sign_in_muted(assigns) do
    assigns = assign(assigns, :passed, Map.take(assigns, @passed))

    ~H"""
    <.auth_page id={"#{@id}-page"} logo={@logo} note={@note} class={@class} {@rest}>
      <.sign_in_simple {@passed} />
    </.auth_page>
    """
  end

  @doc "A quiet page with one card in the middle, a logo over it and small print under it."
  attr :id, :string, default: nil
  attr :logo, :list, default: [], doc: "The block's `:logo` slot."
  attr :note, :list, default: [], doc: "The block's `:note` slot."
  attr :size, :string, default: "sm", values: ~w(sm lg), doc: "`lg` leaves room for a picture."
  attr :card_class, :any, default: nil, doc: "Merged onto the card."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def auth_page(assigns) do
    ~H"""
    <div
      id={@id}
      data-slot="auth-page"
      class={
        cn([
          "@container flex min-h-svh w-full flex-col items-center justify-center bg-muted p-4 sm:p-6",
          @class
        ])
      }
      {@rest}
    >
      <div class={["flex w-full flex-col gap-6", if(@size == "lg", do: "max-w-4xl", else: "max-w-sm")]}>
        <div :if={@logo != []} class="flex items-center gap-2 self-center text-sm font-medium">
          {render_slot(@logo)}
        </div>
        <div
          data-slot="auth-card"
          class={
            cn([
              "min-w-0 rounded-xl border bg-card text-card-foreground shadow-sm",
              @size == "sm" && "p-6",
              @card_class
            ])
          }
        >
          {render_slot(@inner_block)}
        </div>
        <div
          :if={@note != []}
          class="px-4 text-center text-xs text-balance text-muted-foreground [&_a]:text-foreground [&_a]:underline [&_a]:underline-offset-4"
        >
          {render_slot(@note)}
        </div>
      </div>
    </div>
    """
  end
end
