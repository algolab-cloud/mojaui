defmodule SliceAppWeb.SliceLive do
  # The page scripts/install-check.sh adds to a fresh `mix phx.new` app, after
  # `mix moja_ui.init` and `mix moja_ui.add button input select dropdown-menu
  # dialog tooltip`. It uses all six components the way a host would, through
  # the `use SliceAppWeb.Components.UI` line in html_helpers.
  #
  # `?locale=sw` sets the Gettext locale, so the browser test can read the
  # components' Kiswahili text ("Funga" on the dialog's close button).
  use SliceAppWeb, :live_view

  @fruits [
    {"Apple", "apple"},
    {"Banana", "banana"},
    {"Mango", "mango"},
    {"Orange", "orange"}
  ]

  @impl true
  def mount(params, _session, socket) do
    if params["locale"] in ~w(en sw),
      do: Gettext.put_locale(SliceAppWeb.Gettext, params["locale"])

    {:ok,
     assign(socket,
       form: to_form(%{"name" => "", "fruit" => nil}, as: "profile"),
       saved: nil,
       chosen: nil,
       menu_count: 0,
       dialog_open: false,
       invite: %{"email" => ""},
       invited: nil,
       fruits: @fruits
     )}
  end

  @impl true
  def handle_event("validate", %{"profile" => params}, socket) do
    {:noreply, assign(socket, form: to_form(params, as: "profile"))}
  end

  def handle_event("save", %{"profile" => params}, socket) do
    {:noreply,
     assign(socket,
       form: to_form(params, as: "profile"),
       saved: "#{params["name"]} / #{params["fruit"]}"
     )}
  end

  def handle_event("menu", %{"value" => value}, socket) do
    {:noreply, assign(socket, chosen: value, menu_count: socket.assigns.menu_count + 1)}
  end

  def handle_event("dialog-open", %{"open" => open}, socket) do
    {:noreply, assign(socket, dialog_open: open)}
  end

  def handle_event("invite-validate", %{"invite" => params}, socket) do
    {:noreply, assign(socket, invite: params)}
  end

  def handle_event("invite", %{"invite" => params}, socket) do
    {:noreply,
     assign(socket, invite: %{"email" => ""}, invited: params["email"], dialog_open: false)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div id="slice" class="flex flex-col gap-8">
        <div class="flex flex-col gap-1">
          <h1 class="text-2xl font-semibold tracking-tight">mojaui slice</h1>
          <p class="text-sm text-muted-foreground">
            Six components installed with mix moja_ui.add, in a fresh Phoenix app.
          </p>
        </div>

        <section class="rounded-xl border bg-card p-6 text-card-foreground shadow-sm">
          <h2 class="mb-4 text-base font-semibold">Profile</h2>
          <.form
            for={@form}
            id="profile-form"
            phx-change="validate"
            phx-submit="save"
            class="grid gap-6"
          >
            <.field
              :let={c}
              field={@form[:name]}
              label="Name"
              description="As it appears on receipts."
            >
              <.input {c} autocomplete="off" placeholder="Your name" />
            </.field>
            <div class="grid gap-2">
              <.label id="profile-fruit-label" for="profile-fruit">Favourite fruit</.label>
              <.select
                id="profile-fruit"
                field={@form[:fruit]}
                placeholder="Select a fruit"
                options={@fruits}
                class="w-full"
              />
            </div>
            <div class="flex items-center gap-3">
              <.button type="submit" id="profile-save">Save</.button>
              <p id="profile-saved" class="text-sm text-muted-foreground">{@saved}</p>
            </div>
          </.form>
        </section>

        <section class="rounded-xl border bg-card p-6 text-card-foreground shadow-sm">
          <h2 class="mb-4 text-base font-semibold">Actions</h2>
          <div class="flex flex-wrap items-center gap-3">
            <.dropdown_menu id="slice-menu">
              <.dropdown_menu_trigger>
                <.button variant="outline" id="slice-menu-button">
                  Open menu <.icon name="chevron-down" class="size-4 opacity-50" />
                </.button>
              </.dropdown_menu_trigger>
              <.dropdown_menu_content class="w-56">
                <.dropdown_menu_label>My account</.dropdown_menu_label>
                <.dropdown_menu_separator />
                <.dropdown_menu_item on_select="menu" value="profile">Profile</.dropdown_menu_item>
                <.dropdown_menu_item on_select="menu" value="billing">Billing</.dropdown_menu_item>
                <.dropdown_menu_item on_select="menu" value="team">Team</.dropdown_menu_item>
              </.dropdown_menu_content>
            </.dropdown_menu>

            <.dialog id="invite" open={@dialog_open} on_open_change="dialog-open">
              <.dialog_trigger for="invite" variant="outline">Invite a member</.dialog_trigger>
              <.dialog_content for="invite">
                <.dialog_header>
                  <.dialog_title for="invite">Invite a member</.dialog_title>
                  <.dialog_description for="invite">
                    They get an email with a link to join.
                  </.dialog_description>
                </.dialog_header>
                <form
                  id="invite-form"
                  class="grid gap-4"
                  phx-change="invite-validate"
                  phx-submit="invite"
                >
                  <.field
                    :let={c}
                    id="invite-email"
                    name="invite[email]"
                    value={@invite["email"]}
                    label="Email"
                  >
                    <.input {c} type="email" autocomplete="off" />
                  </.field>
                </form>
                <.dialog_footer>
                  <.dialog_close for="invite">
                    <.button variant="outline">Cancel</.button>
                  </.dialog_close>
                  <.button type="submit" form="invite-form" id="invite-send">Send invite</.button>
                </.dialog_footer>
              </.dialog_content>
            </.dialog>

            <.tooltip id="slice-tooltip">
              <.tooltip_trigger>
                <.button variant="secondary" id="slice-tooltip-button">Hover or focus</.button>
              </.tooltip_trigger>
              <.tooltip_content>
                <p>Saved to your library</p>
              </.tooltip_content>
            </.tooltip>
          </div>
          <dl class="mt-4 grid gap-1 text-sm text-muted-foreground">
            <div class="flex gap-2">
              <dt>Menu:</dt>
              <dd id="menu-chosen" data-count={@menu_count}>{@chosen || "nothing yet"}</dd>
            </div>
            <div class="flex gap-2">
              <dt>Dialog:</dt>
              <dd id="dialog-state">{if @dialog_open, do: "open", else: "closed"}</dd>
            </div>
            <div class="flex gap-2">
              <dt>Invited:</dt>
              <dd id="invited">{@invited || "nobody yet"}</dd>
            </div>
          </dl>
        </section>
      </div>
    </Layouts.app>
    """
  end
end
