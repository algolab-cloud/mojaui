defmodule MojaUI.Examples.Form.Settings do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.InputGroup
  import MojaUI.Components.Slider
  import MojaUI.Components.Switch
  import MojaUI.Components.Textarea

  def title, do: dgettext("examples", "Settings")

  def description,
    do: dgettext("examples", "Settings saved with several kinds of control.")

  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:form, fn -> initial_form() end)
     |> assign_new(:saved, fn -> nil end)}
  end

  def handle_event("validate", %{"settings" => params}, socket) do
    {:noreply,
     assign(socket,
       form: to_form(params, as: "settings", errors: errors(params)),
       saved: nil
     )}
  end

  def handle_event("save", %{"settings" => params}, socket) do
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)

    case errors(params) do
      [] ->
        {:noreply,
         assign(socket, form: to_form(params, as: "settings"), saved: params["username"])}

      errors ->
        {:noreply,
         assign(socket, form: to_form(params, as: "settings", errors: errors), saved: nil)}
    end
  end

  defp initial_form, do: to_form(%{"notifications" => "true", "volume" => "40"}, as: "settings")

  defp errors(params) do
    [
      username: blank(params["username"]) || short(params["username"]),
      bio: long(params["bio"])
    ]
    |> Enum.flat_map(fn
      {_field, nil} -> []
      {field, error} -> [{field, error}]
    end)
  end

  defp blank(value) when value in [nil, ""], do: {"can't be blank", []}
  defp blank(_value), do: nil

  defp short(value) do
    if String.length(value) >= 3,
      do: nil,
      else:
        {"should be at least %{count} character(s)", [count: 3, validation: :length, kind: :min]}
  end

  defp long(value) when value in [nil, ""], do: nil

  defp long(value) do
    if String.length(value) <= 160,
      do: nil,
      else: dgettext("examples", "Keep the bio under 160 characters.")
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl">
      <.form
        for={@form}
        id={"#{@id}-form"}
        phx-change="validate"
        phx-submit="save"
        phx-target={@myself}
        class="grid gap-6"
      >
        <.field
          :let={c}
          field={@form[:username]}
          label={dgettext("examples", "Username")}
          description={dgettext("examples", "This is your public name. You can change it later.")}
        >
          <.input_group>
            <.input_group_addon>
              <.input_group_text>@</.input_group_text>
            </.input_group_addon>
            <.input_group_input {c} autocomplete="username" />
          </.input_group>
        </.field>
        <.field
          :let={c}
          field={@form[:bio]}
          label={dgettext("examples", "Bio")}
          description={dgettext("examples", "A few words about you.")}
        >
          <.textarea {c} rows="4" placeholder={dgettext("examples", "Tell us about yourself.")} />
        </.field>
        <.field
          :let={c}
          field={@form[:notifications]}
          orientation="horizontal"
          label={dgettext("examples", "Notifications")}
          description={dgettext("examples", "Get an email when someone signs in.")}
        >
          <.switch {c} />
        </.field>
        <.field
          :let={c}
          field={@form[:volume]}
          label={dgettext("examples", "Volume")}
          description={dgettext("examples", "How loud the alarm rings.")}
        >
          <div class="grid gap-2">
            <.slider {c} min={0} max={100} step={1} />
            <output for={c.id} class="text-sm text-muted-foreground tabular-nums">
              {@form[:volume].value}
            </output>
          </div>
        </.field>
        <.button type="submit">
          {dgettext("examples", "Save settings")}
        </.button>
        <p :if={@saved} id="settings-saved" role="status" class="text-sm text-muted-foreground">
          {dgettext("examples", "Settings saved for %{name}.", name: @saved)}
        </p>
      </.form>
    </div>
    """
  end
end
