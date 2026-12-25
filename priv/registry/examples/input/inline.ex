defmodule MojaUI.Examples.Input.Inline do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Inline with a button")

  def description,
    do: dgettext("examples", "An input and a button on one line, for a search or a sign-up.")

  @impl true
  def render(assigns) do
    ~H"""
    <form id={@id} class="flex w-full max-w-sm items-center gap-2" onsubmit="return false">
      <.input
        name="email"
        type="email"
        aria-label={dgettext("examples", "Email")}
        placeholder={dgettext("examples", "name@example.com")}
      />
      <.button type="submit">{dgettext("examples", "Subscribe")}</.button>
    </form>
    """
  end
end
