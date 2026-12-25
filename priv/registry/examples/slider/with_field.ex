defmodule MojaUI.Examples.Slider.WithField do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Slider

  def title, do: dgettext("examples", "In a field")

  def description,
    do: dgettext("examples", "In a field with a label and help text.")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :errors, [dgettext("examples", "Pick at least 20.")])

    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-8">
      <.field
        :let={c}
        id={"#{@id}-volume"}
        label={dgettext("examples", "Volume")}
        description={dgettext("examples", "How loud the alarm rings.")}
      >
        <.slider {c} name="volume" value={60} />
      </.field>

      <.field
        :let={c}
        id={"#{@id}-radius"}
        label={dgettext("examples", "Search radius")}
        errors={@errors}
      >
        <.slider {c} name="radius" value={10} />
      </.field>
    </div>
    """
  end
end
