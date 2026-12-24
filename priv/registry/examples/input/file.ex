defmodule MojaUI.Examples.Input.File do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "File")

  def description,
    do: dgettext("examples", "A file input keeps the browser's own picker inside the same box.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.field
        :let={c}
        id={"#{@id}-logo"}
        label={dgettext("examples", "Logo")}
        description={dgettext("examples", "PNG or SVG, up to 1 MB.")}
      >
        <.input {c} name="logo" type="file" accept="image/png,image/svg+xml" />
      </.field>
    </div>
    """
  end
end
