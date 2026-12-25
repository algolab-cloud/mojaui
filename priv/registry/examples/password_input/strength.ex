defmodule MojaUI.Examples.PasswordInput.Strength do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.PasswordInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Strength from the server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server judges the password and the bar shows the result.")

  # The example route sends a tick every second, so browser tests can check
  # that the shown password stays across a server patch.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket) do
    {:ok, assign(socket, tick: 0, form: to_form(%{"password" => ""}, as: "signup"))}
  end

  @impl true
  def handle_event("check", %{"signup" => params}, socket) do
    {:noreply, assign(socket, :form, to_form(params, as: "signup"))}
  end

  # A stand-in for the host's own judgement.
  defp strength(""), do: 0

  defp strength(password) do
    kinds = Enum.count([~r/\p{Ll}/u, ~r/\p{Lu}/u, ~r/\d/, ~r/[^\p{L}\d]/u], &(password =~ &1))

    cond do
      String.length(password) < 8 -> 1
      kinds < 2 -> 2
      String.length(password) < 12 or kinds < 3 -> 3
      true -> 4
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.form for={@form} id={"#{@id}-form"} phx-change="check" phx-target={@myself}>
        <.field
          :let={c}
          field={@form[:password]}
          label={dgettext("examples", "New password")}
          description={dgettext("examples", "At least 8 characters.")}
        >
          <.password_input
            {c}
            autocomplete="new-password"
            strength={strength(to_string(@form[:password].value))}
          />
        </.field>
      </.form>
      <span class="sr-only" id={"#{@id}-tick"}>{@tick}</span>
    </div>
    """
  end
end
