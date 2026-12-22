defmodule MojaUI.Examples.PasswordInput.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.PasswordInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Password field")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-current"}>{dgettext("examples", "Password")}</.label>
        <.password_input id={"#{@id}-current"} name="password" />
      </div>
      <div class="grid gap-2">
        <.label for={"#{@id}-small"}>{dgettext("examples", "Door code word")}</.label>
        <.password_input
          id={"#{@id}-small"}
          name="code_word"
          size="sm"
          autocomplete="off"
          value="acacia"
        />
      </div>
    </div>
    """
  end
end
