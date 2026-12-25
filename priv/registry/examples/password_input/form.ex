defmodule MojaUI.Examples.PasswordInput.Form do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Field
  import MojaUI.Components.PasswordInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "In a form")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "In a form with server validation.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, saved: false, form: empty())}

  @impl true
  def handle_event("validate", %{"account" => params}, socket) do
    {:noreply, assign(socket, saved: false, form: changed_form(params))}
  end

  def handle_event("save", %{"account" => params}, socket) do
    # A submit counts the field as used, so its error shows.
    params = Map.reject(params, fn {key, _} -> String.starts_with?(key, "_unused_") end)

    case errors(params) do
      [] -> {:noreply, assign(socket, saved: true, form: empty())}
      _ -> {:noreply, assign(socket, saved: false, form: changed_form(params))}
    end
  end

  defp empty, do: to_form(%{"password" => ""}, as: "account")
  defp changed_form(params), do: to_form(params, as: "account", errors: errors(params))

  defp errors(%{"password" => password}) do
    if String.length(password) < 8,
      do: [password: {"should be at least %{count} character(s)", [count: 8]}],
      else: []
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.form
        for={@form}
        id={"#{@id}-form"}
        phx-change="validate"
        phx-submit="save"
        phx-target={@myself}
        class="grid gap-4"
      >
        <.field :let={c} field={@form[:password]} label={dgettext("examples", "New password")}>
          <.password_input {c} autocomplete="new-password" />
        </.field>
        <.button type="submit" class="w-fit">{dgettext("examples", "Save")}</.button>
        <p :if={@saved} id={"#{@id}-saved"} role="status" class="text-sm font-medium">
          {dgettext("examples", "Password changed.")}
        </p>
      </.form>
    </div>
    """
  end
end
