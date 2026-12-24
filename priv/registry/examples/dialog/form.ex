defmodule MojaUI.Examples.Dialog.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Dialog
  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "A live form")

  def description,
    do: dgettext("examples", "The server validates the form and closes the dialog when it saves.")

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
      <.dialog id="dialog-form" open={@open} on_open_change="open-change" target={@myself}>
        <.dialog_trigger for="dialog-form" variant="outline">
          {dgettext("examples", "Invite a member")}
        </.dialog_trigger>
        <.dialog_content for="dialog-form">
          <.dialog_header>
            <.dialog_title for="dialog-form">{dgettext("examples", "Invite a member")}</.dialog_title>
            <.dialog_description for="dialog-form">
              {dgettext("examples", "The form is checked as you type.")}
            </.dialog_description>
          </.dialog_header>
          <form
            id="dialog-form-form"
            class="grid gap-4"
            phx-change="validate"
            phx-submit="save"
            phx-target={@myself}
          >
            <.field
              :let={c}
              id="dialog-form-name"
              name="profile[name]"
              value={@params["name"]}
              label={dgettext("examples", "Name")}
              errors={List.wrap(@errors["name"])}
            >
              <.input {c} autocomplete="off" />
            </.field>
            <.field
              :let={c}
              id="dialog-form-email"
              name="profile[email]"
              value={@params["email"]}
              label={dgettext("examples", "Email")}
              errors={List.wrap(@errors["email"])}
            >
              <.input {c} type="email" autocomplete="off" />
            </.field>
            <p id="dialog-form-tick" class="text-xs text-muted-foreground">
              {dgettext("examples", "Server updates: %{count}", count: @tick)}
            </p>
          </form>
          <.dialog_footer>
            <.dialog_close for="dialog-form">
              <.button variant="outline">{dgettext("examples", "Cancel")}</.button>
            </.dialog_close>
            <.button type="submit" form="dialog-form-form">{dgettext("examples", "Send invite")}</.button>
          </.dialog_footer>
        </.dialog_content>
      </.dialog>
      <p id="dialog-form-state" class="text-sm text-muted-foreground">
        {if @open,
          do: dgettext("examples", "The server sees the dialog open."),
          else: dgettext("examples", "The server sees the dialog closed.")}
      </p>
      <p :if={@saved} id="dialog-form-saved" class="text-sm">
        {dgettext("examples", "Invited %{name}.", name: @saved)}
      </p>
    </div>
    """
  end
end
