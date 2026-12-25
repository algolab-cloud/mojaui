# Blocks

A block is a finished section of a screen, built from components: a sign-in form, a sidebar with its page, a dashboard. You add it like a component, and it is just as much your code.

## Add one

```sh
mix moja_ui.add sign_in_simple
```

Everything it is built from comes with it, here `alert`, `button`, `checkbox`, `field`, `icon`, `input`, `input_otp` and `label`.

<!-- example: sign_in_simple/basic -->

## Connect it

A block draws the screen and sends events. It holds no data and does no work: it does not sign anybody in, and it knows none of your routes. Your LiveView gives it the values and answers.

```elixir
defmodule MyAppWeb.SignInLive do
  use MyAppWeb, :live_view

  def mount(_params, _session, socket),
    do: {:ok, assign(socket, form: to_form(%{}, as: "user"), error: nil)}

  def handle_event("keep", %{"user" => params}, socket),
    do: {:noreply, assign(socket, form: to_form(params, as: "user"), error: nil)}

  def handle_event("sign_in", %{"user" => params}, socket) do
    # Check the password here, with your own accounts context.
    {:noreply,
     assign(socket, form: to_form(params, as: "user"), error: "Wrong email or password")}
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.sign_in_simple
        id="sign-in"
        form={@form}
        error={@error}
        on_change="keep"
        on_submit="sign_in"
        forgot_href="/password/forgot"
      >
        <:footer>No account yet? <.link navigate="/sign-up">Create one</.link></:footer>
      </.sign_in_simple>
    </Layouts.app>
    """
  end
end
```

A LiveView cannot set a session cookie. When the password is right, give the block `action` with the path of your session controller and set `trigger_action`. The browser then posts the form there. This is how `mix phx.gen.auth` does it too.

## What there is

| Block | What it is |
|---|---|
| [sign_in_simple](/components/sign_in_simple) | A sign-in form, with a step for a one-time code |
| [sign_in_split](/components/sign_in_split) | The same beside a picture or a message |
| [sign_up_simple](/components/sign_up_simple) | A form for a new account |
| [sign_up_split](/components/sign_up_split) | The same beside a picture or a message |
| [sidebar_simple](/components/sidebar_simple) | A page with a menu at the side |
| [sidebar_grouped](/components/sidebar_grouped) | The menu in groups that open and close |
| [sidebar_icons](/components/sidebar_icons) | A menu that folds into icons |
| [sidebar_floating](/components/sidebar_floating) | A menu in a panel that stands free of the edge |
| [sidebar_columns](/components/sidebar_columns) | A bar of two columns: the sections, and the list of the chosen one |
| [sidebar_end](/components/sidebar_end) | A second bar at the other side, with details of what is open |
| [sidebar_calendar](/components/sidebar_calendar) | A bar with a calendar and lists to tick |
| [dashboard_simple](/components/dashboard_simple) | Figures, a chart, a table and a list |

## Make it yours

Open the file and change it. Swap the order, delete a part, write your own headline. For small changes you may not need to: every block takes `class`, and most have slots for a logo, a footer or extra buttons.

One thing to know: some blocks use others. `sign_in_split` is drawn with `sign_in_simple`, and the sidebars with `sidebar_simple`. A change in the simple one shows in all.
