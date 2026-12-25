defmodule MojaUI.Examples.PasswordInput.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.PasswordInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Disabled")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A field that cannot be used.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-2">
      <.label for={"#{@id}-password"}>{dgettext("examples", "Password")}</.label>
      <.password_input id={"#{@id}-password"} name="password" value="acacia" disabled />
    </div>
    """
  end
end
