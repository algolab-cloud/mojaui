defmodule MojaUI.Examples.Input.Field do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Field")

  def description,
    do:
      dgettext(
        "examples",
        "A label, the input and a line of help, tied together by the field component."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.field
        :let={c}
        id={"#{@id}-shop"}
        label={dgettext("examples", "Shop name")}
        description={dgettext("examples", "Customers see this on every receipt.")}
      >
        <.input {c} name="shop" placeholder={dgettext("examples", "For example, Corner Supplies")} />
      </.field>
    </div>
    """
  end
end
