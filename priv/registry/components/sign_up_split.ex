defmodule MojaUI.Components.SignUpSplit do
  @moduledoc """
  A form that makes an account, beside a picture or a message.

  A block, class A. The form is `sign_up_simple`, with all its attributes and
  events; the two halves are those of `sign_in_split`, with `:aside` first. It
  creates nothing.

      <.sign_up_split id="sign-up" form={@form} on_change="check" on_submit="create">
        <:aside>
          <p class="text-lg font-medium">Invoices, quotes and receipts in one place.</p>
        </:aside>
      </.sign_up_split>

  Under 48rem there is one column, and `:aside` is hidden. It fills the
  screen's height; `class` changes that.

  ## Keyboard

  Pattern: none

  No keys of its own. `Enter` in a field submits the form.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.SignInSplit, only: [split_layout: 1]
  import MojaUI.Components.SignUpSimple, only: [sign_up_simple: 1]

  @moja_ui_name "sign_up_split"

  # What goes on to `sign_up_simple` as it is.
  @passed ~w(id form on_submit on_change target action trigger_action error loading disabled title description submit_label show_name password_hint terms terms_href logo providers footer)a

  attr :id, :string, required: true, doc: "Part ids are derived from it."

  attr :form, Phoenix.HTML.Form,
    required: true,
    doc: "Its fields are `name`, `email`, `password` and `terms`."

  attr :on_submit, :any,
    default: nil,
    doc: "An event name or a `%JS{}` for `phx-submit`. Required unless `action` is given."

  attr :on_change, :any, default: nil, doc: "An event name or a `%JS{}` for `phx-change`."
  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :action, :string, default: nil, doc: "Where the browser posts the form."

  attr :trigger_action, :boolean,
    default: false,
    doc: "Posts the form to `action` now (`phx-trigger-action`)."

  attr :error, :string, default: nil, doc: "What went wrong with the whole attempt."
  attr :loading, :boolean, default: false, doc: "The button shows that the host is at work."
  attr :disabled, :boolean, default: false, doc: "Turns the whole form off."
  attr :title, :string, default: nil, doc: "Defaults to \"Create an account\"."
  attr :description, :string, default: nil, doc: "A line under the title."
  attr :submit_label, :string, default: nil, doc: "Defaults to \"Create account\"."
  attr :show_name, :boolean, default: true, doc: "Asks for the person's name."
  attr :password_hint, :string, default: nil, doc: "The password's rules, under the field."

  attr :terms, :string,
    default: nil,
    doc: "The words beside a checkbox the person must tick. No checkbox without them."

  attr :terms_href, :string, default: nil, doc: "Where the terms are read."

  attr :aside_side, :string,
    default: "start",
    values: ~w(start end),
    doc: "The side `:aside` is on. `start` is the left in left-to-right text."

  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :aside,
    doc:
      "A picture or a few words beside the form. Hidden where the block is narrower than 48rem."

  slot :logo, doc: "A mark above the title."
  slot :providers, doc: "Other ways to sign up, under the form, after \"or\"."
  slot :footer, doc: "A last line, such as a link to sign in."

  def sign_up_split(assigns) do
    assigns = assign(assigns, :passed, Map.take(assigns, @passed))

    ~H"""
    <.split_layout id={"#{@id}-split"} aside_side={@aside_side} class={@class} {@rest}>
      <.sign_up_simple {@passed} />
      <:aside :if={@aside != []}>{render_slot(@aside)}</:aside>
    </.split_layout>
    """
  end
end
