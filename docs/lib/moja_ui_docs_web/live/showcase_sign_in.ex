defmodule MojaUIDocsWeb.ShowcaseSignIn do
  @moduledoc """
  A sign-in page with both its steps, a password and a code. It checks only the
  form of what is typed, says so, and keeps nothing.
  """
  use Phoenix.LiveComponent
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.SignInSplit

  @impl true
  def mount(socket), do: {:ok, start(socket)}

  defp start(socket),
    do: assign(socket, form: entry(), step: "credentials", error: nil, email: nil)

  defp entry(params \\ %{}), do: to_form(params, as: "entry")

  @impl true
  def handle_event("change", %{"entry" => params}, socket),
    do: {:noreply, assign(socket, form: entry(params))}

  def handle_event("sign_in", %{"entry" => params}, %{assigns: %{step: "code"}} = socket) do
    if (params["code"] || "") =~ ~r/\A\d{6}\z/,
      do: {:noreply, assign(socket, step: "in", error: nil)},
      else: {:noreply, assign(socket, error: dgettext("pages", "The code has 6 numbers."))}
  end

  def handle_event("sign_in", %{"entry" => params}, socket) do
    if String.length(params["password"] || "") < 8 do
      {:noreply,
       assign(socket,
         form: entry(params),
         error: dgettext("pages", "Type a password of 8 characters or more. Any will do here.")
       )}
    else
      {:noreply, assign(socket, step: "code", email: params["email"], form: entry(), error: nil)}
    end
  end

  def handle_event("start", _params, socket), do: {:noreply, start(socket)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="overflow-hidden rounded-xl border bg-background shadow-sm">
      <.sign_in_split
        :if={@step != "in"}
        id={"#{@id}-form"}
        class="min-h-180 rounded-none! border-0!"
        form={@form}
        step={@step}
        error={@error}
        on_change="change"
        on_submit="sign_in"
        on_back="start"
        target={@myself}
        description={description(@step)}
      >
        <:logo><.icon name="layout-dashboard" class="size-6" /></:logo>
        <:aside>
          <p class="max-w-md text-3xl font-semibold tracking-tight text-balance">
            {dgettext("pages", "The day's sales, stock and tasks in one place.")}
          </p>
          <p class="text-sm text-muted-foreground">
            {dgettext("pages", "This page is an example. What you type is not kept.")}
          </p>
        </:aside>
      </.sign_in_split>
      <div
        :if={@step == "in"}
        class="flex min-h-180 flex-col items-center justify-center gap-4 p-6 text-center"
      >
        <span class="grid size-12 place-items-center rounded-xl bg-primary text-primary-foreground">
          <.icon name="check" class="size-6" />
        </span>
        <div role="status">
          <h2 class="text-2xl font-semibold tracking-tight">{dgettext("pages", "You are in")}</h2>
          <p class="mt-1 text-muted-foreground">{@email}</p>
        </div>
        <div class="flex flex-wrap justify-center gap-2">
          <.button patch="/examples/dashboard">{dgettext("pages", "Open the dashboard")}</.button>
          <.button variant="outline" phx-click="start" phx-target={@myself}>
            {dgettext("pages", "Start again")}
          </.button>
        </div>
      </div>
    </div>
    """
  end

  defp description("code"), do: dgettext("pages", "Type any 6 numbers: this is only an example.")

  defp description(_step),
    do: dgettext("pages", "Any email and a password of 8 characters or more.")
end
