defmodule MojaUI.Examples.Drawer.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Drawer
  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "A live form")

  def description,
    do: dgettext("examples", "A form in a drawer, saved on the server.")

  # The server sends a tick every second, so the form is patched while the
  # person types in it.
  def tick?, do: true

  def mount(socket) do
    {:ok,
     assign(socket,
       tick: 0,
       open: false,
       saved: nil,
       params: %{"name" => "", "email" => ""},
       errors: %{}
     )}
  end

  def handle_event("open-change", %{"open" => open}, socket) do
    {:noreply, assign(socket, :open, open)}
  end

  def handle_event("validate", %{"profile" => params}, socket) do
    # LiveView marks a field nobody has touched yet with `_unused_`, also when it
    # sends the form back after a lost connection. Its error waits.
    errors = Map.reject(validate(params), fn {field, _} -> params["_unused_" <> field] end)
    {:noreply, assign(socket, params: params, errors: errors)}
  end

  def handle_event("save", %{"profile" => params}, socket) do
    case validate(params) do
      errors when errors == %{} ->
        {:noreply, assign(socket, open: false, saved: params["name"], errors: %{})}

      errors ->
        {:noreply, assign(socket, params: params, errors: errors)}
    end
  end

  defp validate(params) do
    name = String.trim(params["name"] || "")
    email = String.trim(params["email"] || "")

    %{}
    |> then(fn e ->
      if String.length(name) < 2,
        do: Map.put(e, "name", dgettext("examples", "Name must be at least 2 characters.")),
        else: e
    end)
    |> then(fn e ->
      if email != "" and not String.contains?(email, "@"),
        do: Map.put(e, "email", dgettext("examples", "Enter a valid email address.")),
        else: e
    end)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-3">
      <.drawer id="drawer-form" open={@open} on_open_change="open-change" target={@myself}>
        <.drawer_trigger for="drawer-form" variant="outline">
          {dgettext("examples", "Invite a member")}
        </.drawer_trigger>
        <.drawer_content for="drawer-form">
          <div class="mx-auto w-full max-w-sm">
            <.drawer_header>
              <.drawer_title for="drawer-form">
                {dgettext("examples", "Invite a member")}
              </.drawer_title>
              <.drawer_description for="drawer-form">
                {dgettext("examples", "The form is checked as you type.")}
              </.drawer_description>
            </.drawer_header>
            <form
              id="drawer-form-form"
              class="grid gap-4 px-4"
              phx-change="validate"
              phx-submit="save"
              phx-target={@myself}
            >
              <.field
                :let={c}
                id="drawer-form-name"
                name="profile[name]"
                value={@params["name"]}
                label={dgettext("examples", "Name")}
                errors={List.wrap(@errors["name"])}
              >
                <.input {c} autocomplete="off" />
              </.field>
              <.field
                :let={c}
                id="drawer-form-email"
                name="profile[email]"
                value={@params["email"]}
                label={dgettext("examples", "Email")}
                errors={List.wrap(@errors["email"])}
              >
                <.input {c} type="email" autocomplete="off" />
              </.field>
              <p id="drawer-form-tick" class="text-xs text-muted-foreground">
                {dgettext("examples", "Server updates: %{count}", count: @tick)}
              </p>
            </form>
            <.drawer_footer>
              <.button type="submit" form="drawer-form-form">{dgettext("examples", "Send invite")}</.button>
              <.drawer_close for="drawer-form">
                <.button variant="outline" class="w-full">{dgettext("examples", "Cancel")}</.button>
              </.drawer_close>
            </.drawer_footer>
          </div>
        </.drawer_content>
      </.drawer>
      <p id="drawer-form-state" class="text-sm text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server sees the drawer open."),
          else: dgettext("examples", "The server sees the drawer closed.")}
      </p>
      <p :if={@saved} id="drawer-form-saved" class="text-sm">
        {dgettext("examples", "Invited %{name}.", name: @saved)}
      </p>
    </div>
    """
  end
end
