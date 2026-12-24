defmodule MojaUI.Examples.Input.Grid do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Grid")

  def description,
    do: dgettext("examples", "Short fields sit side by side and stack on a phone.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-4 sm:grid-cols-2">
      <.field :let={c} id={"#{@id}-first"} label={dgettext("examples", "First name")}>
        <.input {c} name="first" autocomplete="given-name" />
      </.field>
      <.field :let={c} id={"#{@id}-last"} label={dgettext("examples", "Last name")}>
        <.input {c} name="last" autocomplete="family-name" />
      </.field>
    </div>
    """
  end
end
