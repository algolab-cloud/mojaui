defmodule MojaUI.Examples.AppWelcome.Loading do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AppWelcome

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "While the steps load")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.app_welcome
        id={"#{@id}-block"}
        title={dgettext("examples", "Welcome, Asha")}
        description={dgettext("examples", "Four short steps, and the shop is open.")}
        steps={[]}
        loading
      >
      </.app_welcome>
    </div>
    """
  end
end
