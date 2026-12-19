defmodule ContainersWeb.LabLive do
  @moduledoc """
  M0-01 lab: UI SDK containers (dialog, popover, tabs) under the `:attrs`
  strategy of plan 6.1.

  No `phx-update="ignore"` anywhere. Every UI SDK part, and every native element
  a part binds (trigger and close buttons), carries `part_attrs/0`, which is
  `phx-mounted={JS.ignore_attributes(...)}`.

  Each widget sits in a plain wrapper `<div data-lab-root>` that the server
  patches freely. Server-owned state travels on that wrapper
  (`data-lab-open`, `data-lab-value`), never on the `<ui-*>` root: the root
  ignores every `data-*` attribute, so a value put there would be ignored too.
  `assets/js/app.js` mirrors the wrapper attributes into the element's
  properties, and the colocated hook `.LabRoot` pushes the element's own
  changes back to the server.

  To keep every part patched on every render, each part also carries
  `lab-rev={@rev}`, an attribute outside the ignore list that changes on each
  server re-render.
  """
  use ContainersWeb, :live_view

  alias Phoenix.LiveView.JS

  # Plan 6.1's list plus "style": UI SDK positions popups with inline styles
  # (`anchor-name` on the trigger, `position-anchor`, `inset` and the
  # `--anchor-*` variables on the content); without it the first patch after
  # opening drops the popover to the corner of the viewport.
  @ignored ["role", "aria-*", "data-*", "tabindex", "popover", "open", "inert", "hidden", "style"]

  @doc "The attributes every UI SDK part carries under the `:attrs` strategy."
  def part_attrs, do: %{"phx-mounted" => JS.ignore_attributes(@ignored)}

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: :timer.send_interval(1000, :tick)

    {:ok,
     socket
     |> assign(
       rev: 0,
       ticks: 0,
       form: to_form(%{"name" => ""}, as: :profile),
       errors: [],
       row_id: 0
     )
     |> stream(:rows, [])}
  end

  # Widget state lives in the URL, so a reconnect (which mounts the LiveView
  # again) comes back to the same state and a push_patch carries it.
  @impl true
  def handle_params(params, _uri, socket) do
    {:noreply,
     assign(socket,
       n: params["n"],
       dialog_open: params["dialog"] == "open",
       popover_open: params["popover"] == "open",
       tab: params["tab"] || "account"
     )}
  end

  @impl true
  def handle_info(:tick, socket) do
    id = socket.assigns.row_id + 1

    {:noreply,
     socket
     |> assign(ticks: socket.assigns.ticks + 1, row_id: id)
     |> stream_insert(:rows, %{id: id, label: "Row #{id}"})}
  end

  @impl true
  def handle_event("rerender", _params, socket) do
    {:noreply, update(socket, :rev, &(&1 + 1))}
  end

  def handle_event("patch", _params, socket) do
    n = to_string(String.to_integer(socket.assigns.n || "0") + 1)
    {:noreply, socket |> update(:rev, &(&1 + 1)) |> patch_state(n: n)}
  end

  def handle_event("validate", %{"profile" => params}, socket) do
    {:noreply,
     socket
     |> assign(form: to_form(params, as: :profile), errors: validate(params))
     |> update(:rev, &(&1 + 1))}
  end

  def handle_event("save", %{"profile" => params}, socket) do
    {:noreply, assign(socket, form: to_form(params, as: :profile), errors: validate(params))}
  end

  def handle_event("server_open", %{"widget" => "dialog"}, socket),
    do: {:noreply, patch_state(socket, dialog_open: true)}

  def handle_event("server_close", %{"widget" => "dialog"}, socket),
    do: {:noreply, patch_state(socket, dialog_open: false)}

  def handle_event("server_open", %{"widget" => "popover"}, socket),
    do: {:noreply, patch_state(socket, popover_open: true)}

  def handle_event("server_close", %{"widget" => "popover"}, socket),
    do: {:noreply, patch_state(socket, popover_open: false)}

  def handle_event("server_tab", %{"tab" => tab}, socket),
    do: {:noreply, patch_state(socket, tab: tab)}

  # Pushed by the `.LabRoot` hook when the user changes a widget.
  def handle_event("open_change", %{"id" => "dialog-root", "open" => open}, socket),
    do: {:noreply, patch_state(socket, dialog_open: open)}

  def handle_event("open_change", %{"id" => "popover-root", "open" => open}, socket),
    do: {:noreply, patch_state(socket, popover_open: open)}

  def handle_event("value_change", %{"id" => "tabs-root", "value" => value}, socket),
    do: {:noreply, patch_state(socket, tab: value)}

  defp patch_state(socket, changes) do
    state =
      Map.merge(
        Map.take(socket.assigns, [:n, :dialog_open, :popover_open, :tab]),
        Map.new(changes)
      )

    query =
      [
        n: state.n,
        dialog: state.dialog_open && "open",
        popover: state.popover_open && "open",
        tab: state.tab != "account" && state.tab
      ]
      |> Enum.filter(fn {_k, v} -> v end)

    push_patch(socket, to: if(query == [], do: ~p"/", else: ~p"/?#{query}"))
  end

  defp validate(params) do
    name = params["name"] || ""

    cond do
      name == "" -> ["Name is required"]
      String.length(name) < 3 -> ["Name must be at least 3 characters"]
      true -> []
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main class="mx-auto max-w-3xl space-y-8 p-6">
      <script :type={Phoenix.LiveView.ColocatedHook} name=".LabRoot">
        // Sends the element's own changes to the server (a minimal version of
        // plan 6.2's push). A script write to `open` or `value` fires no event,
        // so a server write is never echoed back.
        export default {
          mounted() {
            this.onOpen = (e) => {
              if (e.target !== this.el.firstElementChild) return
              this.pushEvent("open_change", {id: this.el.id, open: e.detail.value === true})
            }
            this.onValue = (e) => {
              if (e.target !== this.el.firstElementChild) return
              this.pushEvent("value_change", {id: this.el.id, value: e.detail.value})
            }
            this.el.addEventListener("openchange", this.onOpen, true)
            this.el.addEventListener("valuechange", this.onValue, true)
          },
          destroyed() {
            this.el.removeEventListener("openchange", this.onOpen, true)
            this.el.removeEventListener("valuechange", this.onValue, true)
          }
        }
      </script>

      <header class="space-y-2">
        <h1 class="text-xl font-semibold">Container strategy lab</h1>
        <p id="status" class="text-sm">
          rev <span id="rev">{@rev}</span>
          · ticks <span id="ticks">{@ticks}</span>
          · n <span id="param-n">{@n || "-"}</span>
          · dialog_open <span id="server-dialog-open">{@dialog_open}</span>
          · popover_open <span id="server-popover-open">{@popover_open}</span>
          · tab <span id="server-tab">{@tab}</span>
        </p>
        <div class="flex flex-wrap gap-2">
          <button id="btn-rerender" type="button" class="btn btn-sm" phx-click="rerender">
            Re-render
          </button>
          <button id="btn-patch" type="button" class="btn btn-sm" phx-click="patch">
            push_patch
          </button>
          <.link id="link-away" navigate={~p"/other"} class="btn btn-sm">Navigate away</.link>
          <button
            id="btn-server-open-dialog"
            type="button"
            class="btn btn-sm"
            phx-click="server_open"
            phx-value-widget="dialog"
          >
            Server: open dialog
          </button>
          <button
            id="btn-server-open-popover"
            type="button"
            class="btn btn-sm"
            phx-click="server_open"
            phx-value-widget="popover"
          >
            Server: open popover
          </button>
          <button
            id="btn-server-close-popover"
            type="button"
            class="btn btn-sm"
            phx-click="server_close"
            phx-value-widget="popover"
          >
            Server: close popover
          </button>
          <button
            id="btn-server-tab"
            type="button"
            class="btn btn-sm"
            phx-click="server_tab"
            phx-value-tab="password"
          >
            Server: tab password
          </button>
        </div>
      </header>

      <%!-- Dialog --%>
      <section class="space-y-2">
        <h2 class="font-medium">Dialog</h2>
        <div
          id="dialog-root"
          data-lab-root="dialog"
          data-lab-open={to_string(@dialog_open)}
          phx-hook=".LabRoot"
        >
          <ui-dialog id="dialog" data-lab-part="dialog" lab-rev={@rev} {part_attrs()}>
            <ui-dialog-trigger
              id="dialog-trigger"
              data-lab-part="dialog-trigger"
              lab-rev={@rev}
              {part_attrs()}
            >
              <button
                id="dialog-trigger-button"
                type="button"
                class="btn"
                data-lab-part="dialog-trigger-button"
                lab-rev={@rev}
                {part_attrs()}
              >
                Edit profile
              </button>
            </ui-dialog-trigger>
            <ui-dialog-backdrop
              hidden
              class="fixed inset-0 bg-black/50"
              id="dialog-backdrop"
              data-lab-part="dialog-backdrop"
              lab-rev={@rev}
              {part_attrs()}
            >
            </ui-dialog-backdrop>
            <ui-dialog-content
              hidden
              class="fixed top-1/2 left-1/2 w-[28rem] -translate-x-1/2 -translate-y-1/2 space-y-3 rounded-lg border bg-base-100 p-6 shadow-lg"
              id="dialog-content"
              data-lab-part="dialog-content"
              lab-rev={@rev}
              {part_attrs()}
            >
              <ui-dialog-title
                class="block text-lg font-semibold"
                id="dialog-title"
                data-lab-part="dialog-title"
                lab-rev={@rev}
                {part_attrs()}
              >
                Edit profile (rev {@rev})
              </ui-dialog-title>
              <ui-dialog-description
                class="block text-sm"
                id="dialog-description"
                data-lab-part="dialog-description"
                lab-rev={@rev}
                {part_attrs()}
              >
                Changes are checked as you type. Ticks: {@ticks}.
              </ui-dialog-description>

              <.form
                for={@form}
                id="profile-form"
                phx-change="validate"
                phx-submit="save"
                class="space-y-1"
              >
                <label for={@form[:name].id} class="block text-sm">Name</label>
                <input
                  type="text"
                  id={@form[:name].id}
                  name={@form[:name].name}
                  value={@form[:name].value}
                  autocomplete="off"
                  class="input input-sm w-full"
                />
                <p :for={msg <- @errors} class="form-error text-sm text-error">{msg}</p>
              </.form>

              <ul id="rows" phx-update="stream" class="max-h-24 overflow-auto text-xs">
                <li :for={{dom_id, row} <- @streams.rows} id={dom_id} class="row">
                  {row.label}
                </li>
              </ul>

              <div class="flex gap-2">
                <button
                  id="btn-server-close-dialog"
                  type="button"
                  class="btn btn-sm"
                  phx-click="server_close"
                  phx-value-widget="dialog"
                >
                  Server: close dialog
                </button>
                <ui-dialog-close
                  id="dialog-close"
                  data-lab-part="dialog-close"
                  lab-rev={@rev}
                  {part_attrs()}
                >
                  <button
                    id="dialog-close-button"
                    type="button"
                    class="btn btn-sm"
                    data-lab-part="dialog-close-button"
                    lab-rev={@rev}
                    {part_attrs()}
                  >
                    Done
                  </button>
                </ui-dialog-close>
              </div>
            </ui-dialog-content>
          </ui-dialog>
        </div>
      </section>

      <%!-- Popover --%>
      <section class="space-y-2">
        <h2 class="font-medium">Popover</h2>
        <div
          id="popover-root"
          data-lab-root="popover"
          data-lab-open={to_string(@popover_open)}
          phx-hook=".LabRoot"
        >
          <ui-popover id="popover" data-lab-part="popover" lab-rev={@rev} {part_attrs()}>
            <ui-popover-trigger
              id="popover-trigger"
              data-lab-part="popover-trigger"
              lab-rev={@rev}
              {part_attrs()}
            >
              <button
                id="popover-trigger-button"
                type="button"
                class="btn"
                data-lab-part="popover-trigger-button"
                lab-rev={@rev}
                {part_attrs()}
              >
                Share
              </button>
            </ui-popover-trigger>
            <ui-popover-content
              class="m-0 w-72 space-y-2 rounded-md border bg-base-100 p-4 shadow-md"
              id="popover-content"
              data-lab-part="popover-content"
              lab-rev={@rev}
              {part_attrs()}
            >
              <ui-popover-title
                class="block font-medium"
                id="popover-title"
                data-lab-part="popover-title"
                lab-rev={@rev}
                {part_attrs()}
              >
                Share (rev {@rev})
              </ui-popover-title>
              <ui-popover-description
                class="block text-sm"
                id="popover-description"
                data-lab-part="popover-description"
                lab-rev={@rev}
                {part_attrs()}
              >
                Ticks: {@ticks}
              </ui-popover-description>
              <input id="popover-input" type="text" class="input input-sm w-full" />
              <ui-popover-close
                id="popover-close"
                data-lab-part="popover-close"
                lab-rev={@rev}
                {part_attrs()}
              >
                <button
                  id="popover-close-button"
                  type="button"
                  class="btn btn-sm"
                  data-lab-part="popover-close-button"
                  lab-rev={@rev}
                  {part_attrs()}
                >
                  Close
                </button>
              </ui-popover-close>
            </ui-popover-content>
          </ui-popover>
        </div>
      </section>

      <%!-- Tabs --%>
      <section class="space-y-2">
        <h2 class="font-medium">Tabs</h2>
        <div id="tabs-root" data-lab-root="tabs" data-lab-value={@tab} phx-hook=".LabRoot">
          <ui-tabs
            default-value="account"
            id="tabs"
            data-lab-part="tabs"
            lab-rev={@rev}
            {part_attrs()}
          >
            <ui-tabs-list
              aria-label="Settings"
              class="flex gap-1"
              id="tabs-list"
              data-lab-part="tabs-list"
              lab-rev={@rev}
              {part_attrs()}
            >
              <ui-tabs-tab
                value="account"
                id="tabs-tab-account"
                data-lab-part="tabs-tab-account"
                lab-rev={@rev}
                {part_attrs()}
              >
                <button
                  id="tab-account"
                  type="button"
                  class="btn btn-sm"
                  data-lab-part="tabs-tab-account-button"
                  lab-rev={@rev}
                  {part_attrs()}
                >
                  Account
                </button>
              </ui-tabs-tab>
              <ui-tabs-tab
                value="password"
                id="tabs-tab-password"
                data-lab-part="tabs-tab-password"
                lab-rev={@rev}
                {part_attrs()}
              >
                <button
                  id="tab-password"
                  type="button"
                  class="btn btn-sm"
                  data-lab-part="tabs-tab-password-button"
                  lab-rev={@rev}
                  {part_attrs()}
                >
                  Password
                </button>
              </ui-tabs-tab>
            </ui-tabs-list>
            <ui-tabs-panel
              value="account"
              class="block p-2"
              id="tabs-panel-account"
              data-lab-part="tabs-panel-account"
              lab-rev={@rev}
              {part_attrs()}
            >
              Account panel, ticks {@ticks}
            </ui-tabs-panel>
            <ui-tabs-panel
              value="password"
              class="block p-2"
              id="tabs-panel-password"
              data-lab-part="tabs-panel-password"
              lab-rev={@rev}
              {part_attrs()}
            >
              Password panel, ticks {@ticks}
            </ui-tabs-panel>
          </ui-tabs>
        </div>
      </section>

      <%!-- Alert dialog --%>
      <section class="space-y-2">
        <h2 class="font-medium">Alert dialog</h2>
        <div id="alert-dialog-root" data-lab-root="alert-dialog">
          <ui-alert-dialog
            id="alert-dialog"
            data-lab-part="alert-dialog"
            lab-rev={@rev}
            {part_attrs()}
          >
            <ui-alert-dialog-trigger
              id="alert-dialog-trigger"
              data-lab-part="alert-dialog-trigger"
              lab-rev={@rev}
              {part_attrs()}
            >
              <button
                id="alert-dialog-trigger-button"
                data-lab-part="alert-dialog-trigger-button"
                class="btn"
                type="button"
                lab-rev={@rev}
                {part_attrs()}
              >Delete project</button>
            </ui-alert-dialog-trigger><ui-alert-dialog-backdrop
              id="alert-dialog-backdrop"
              data-lab-part="alert-dialog-backdrop"
              class="fixed inset-0 bg-black/50"
              hidden
              lab-rev={@rev}
              {part_attrs()}
            >
            </ui-alert-dialog-backdrop><ui-alert-dialog-content
              id="alert-dialog-content"
              data-lab-part="alert-dialog-content"
              class="fixed top-1/2 left-1/2 w-[26rem] -translate-x-1/2 -translate-y-1/2 space-y-3 rounded-lg border bg-base-100 p-6 shadow-lg"
              hidden
              lab-rev={@rev}
              {part_attrs()}
            >
              <ui-alert-dialog-title
                id="alert-dialog-title"
                data-lab-part="alert-dialog-title"
                class="block text-lg font-semibold"
                lab-rev={@rev}
                {part_attrs()}
              >
                Delete this project? (rev {@rev})
              </ui-alert-dialog-title><ui-alert-dialog-description
                id="alert-dialog-description"
                data-lab-part="alert-dialog-description"
                class="block text-sm"
                lab-rev={@rev}
                {part_attrs()}
              >
                Ticks: {@ticks}.
              </ui-alert-dialog-description><div class="flex gap-2">
                <ui-alert-dialog-close
                  id="alert-dialog-cancel"
                  data-lab-part="alert-dialog-cancel"
                  lab-rev={@rev}
                  {part_attrs()}
                >
                  <button
                    id="alert-dialog-cancel-button"
                    data-lab-part="alert-dialog-cancel-button"
                    class="btn btn-sm"
                    type="button"
                    lab-rev={@rev}
                    {part_attrs()}
                  >Cancel</button>
                </ui-alert-dialog-close><ui-alert-dialog-close
                  id="alert-dialog-confirm"
                  data-lab-part="alert-dialog-confirm"
                  value="confirm"
                  lab-rev={@rev}
                  {part_attrs()}
                >
                  <button
                    id="alert-dialog-confirm-button"
                    data-lab-part="alert-dialog-confirm-button"
                    class="btn btn-sm"
                    type="button"
                    lab-rev={@rev}
                    {part_attrs()}
                  >Delete</button>
                </ui-alert-dialog-close>
              </div>
            </ui-alert-dialog-content>
          </ui-alert-dialog>
        </div>
      </section>

      <%!-- Drawer (also the sheet) --%>
      <section class="space-y-2">
        <h2 class="font-medium">Drawer</h2>
        <div id="drawer-root" data-lab-root="drawer">
          <ui-drawer id="drawer" data-lab-part="drawer" lab-rev={@rev} {part_attrs()}>
            <ui-drawer-trigger
              id="drawer-trigger"
              data-lab-part="drawer-trigger"
              lab-rev={@rev}
              {part_attrs()}
            >
              <button
                id="drawer-trigger-button"
                data-lab-part="drawer-trigger-button"
                class="btn"
                type="button"
                lab-rev={@rev}
                {part_attrs()}
              >Filters</button>
            </ui-drawer-trigger><ui-drawer-backdrop
              id="drawer-backdrop"
              data-lab-part="drawer-backdrop"
              class="bg-black/30"
              hidden
              lab-rev={@rev}
              {part_attrs()}
            >
            </ui-drawer-backdrop>
            <%!-- Rendered by the server: without it UI SDK inserts its own
                 viewport around the content, which the next patch removes. --%>
            <ui-drawer-viewport
              id="drawer-viewport"
              data-lab-part="drawer-viewport"
              hidden
              lab-rev={@rev}
              {part_attrs()}
            >
              <ui-drawer-content
                id="drawer-content"
                data-lab-part="drawer-content"
                class="block h-64 w-full space-y-2 rounded-t-lg border bg-base-100 p-6"
                hidden
                lab-rev={@rev}
                {part_attrs()}
              >
                <ui-drawer-title
                  id="drawer-title"
                  data-lab-part="drawer-title"
                  class="block text-lg font-semibold"
                  lab-rev={@rev}
                  {part_attrs()}
                >
                  Filters (rev {@rev})
                </ui-drawer-title><ui-drawer-description
                  id="drawer-description"
                  data-lab-part="drawer-description"
                  class="block text-sm"
                  lab-rev={@rev}
                  {part_attrs()}
                >
                  Ticks: {@ticks}.
                </ui-drawer-description><input id="drawer-input" type="text" class="input input-sm" /><ui-drawer-close
                  id="drawer-close"
                  data-lab-part="drawer-close"
                  lab-rev={@rev}
                  {part_attrs()}
                >
                  <button
                    id="drawer-close-button"
                    data-lab-part="drawer-close-button"
                    class="btn btn-sm"
                    type="button"
                    lab-rev={@rev}
                    {part_attrs()}
                  >Done</button>
                </ui-drawer-close>
              </ui-drawer-content>
            </ui-drawer-viewport>
          </ui-drawer>
        </div>
      </section>

      <%!-- Command --%>
      <section class="space-y-2">
        <h2 class="font-medium">Command</h2>
        <div id="command-root" data-lab-root="command">
          <ui-command
            id="command"
            data-lab-part="command"
            class="block w-72 rounded-md border p-2"
            lab-rev={@rev}
            {part_attrs()}
          >
            <ui-command-input
              id="command-input"
              data-lab-part="command-input"
              lab-rev={@rev}
              {part_attrs()}
            >
              <input
                id="command-input-field"
                data-lab-part="command-input-field"
                class="input input-sm w-full"
                type="text"
                aria-label="Search commands"
                autocomplete="off"
                lab-rev={@rev}
                {part_attrs()}
              />
            </ui-command-input><ui-command-empty
              id="command-empty"
              data-lab-part="command-empty"
              class="hidden text-sm data-empty:block"
              lab-rev={@rev}
              {part_attrs()}
            >
              No commands found.
            </ui-command-empty><ui-command-list
              id="command-list"
              data-lab-part="command-list"
              class="block"
              lab-rev={@rev}
              {part_attrs()}
            >
              <ui-command-item
                id="command-item-new-file"
                data-lab-part="command-item-new-file"
                class="block rounded-sm px-2 py-1 data-highlighted:bg-base-200"
                value="new-file"
                lab-rev={@rev}
                {part_attrs()}
              >
                New file ({@ticks})
              </ui-command-item><ui-command-item
                id="command-item-new-folder"
                data-lab-part="command-item-new-folder"
                class="block rounded-sm px-2 py-1 data-highlighted:bg-base-200"
                value="new-folder"
                lab-rev={@rev}
                {part_attrs()}
              >
                New folder ({@ticks})
              </ui-command-item><ui-command-item
                id="command-item-settings"
                data-lab-part="command-item-settings"
                class="block rounded-sm px-2 py-1 data-highlighted:bg-base-200"
                value="settings"
                lab-rev={@rev}
                {part_attrs()}
              >
                Settings ({@ticks})
              </ui-command-item>
            </ui-command-list>
          </ui-command>
        </div>
      </section>
    </main>
    """
  end
end
