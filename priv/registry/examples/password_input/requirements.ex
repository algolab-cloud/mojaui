defmodule MojaUI.Examples.PasswordInput.Requirements do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.PasswordInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Requirements")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server says which are met, and a tick is drawn for each one.")

  @impl true
  def mount(socket) do
    {:ok, assign(socket, :form, to_form(%{"password" => ""}, as: "join"))}
  end

  @impl true
  def handle_event("check", %{"join" => params}, socket) do
    {:noreply, assign(socket, :form, to_form(params, as: "join"))}
  end

  # A stand-in for the host's own rules.
  defp requirements(form) do
    password = to_string(form[:password].value)

    [
      %{
        text: dgettext("examples", "At least 8 characters"),
        met: String.length(password) >= 8
      },
      %{text: dgettext("examples", "A small letter"), met: password =~ ~r/\p{Ll}/u},
      %{text: dgettext("examples", "A capital letter"), met: password =~ ~r/\p{Lu}/u},
      %{text: dgettext("examples", "A number"), met: password =~ ~r/\d/}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.form for={@form} id={"#{@id}-form"} phx-change="check" phx-target={@myself}>
        <.field :let={c} field={@form[:password]} label={dgettext("examples", "New password")}>
          <.password_input
            {c}
            autocomplete="new-password"
            meter="line"
            strength={Enum.count(requirements(@form), & &1.met)}
            requirements={requirements(@form)}
          />
        </.field>
      </.form>
    </div>
    """
  end
end
