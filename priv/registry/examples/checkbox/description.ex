defmodule MojaUI.Examples.Checkbox.Description do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Checkbox
  import MojaUI.Components.Field

  def title, do: dgettext("examples", "With a description")

  def description,
    do: dgettext("examples", "A line under the label says what ticking it does.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm p-6">
      <.field
        :let={c}
        id="checkbox-description"
        orientation="horizontal"
        label={dgettext("examples", "Weekly summary")}
        description={dgettext("examples", "We email you the week's calls every Monday.")}
      >
        <.checkbox {c} name="checkbox-description" checked />
      </.field>
    </div>
    """
  end
end
