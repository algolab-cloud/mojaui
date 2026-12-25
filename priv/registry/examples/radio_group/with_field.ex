defmodule MojaUI.Examples.RadioGroup.WithField do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.RadioGroup

  def title, do: dgettext("examples", "In a field")

  def description,
    do: dgettext("examples", "In a field with a label, help text and an error.")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :errors, [dgettext("examples", "Choose a plan to continue.")])

    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-8">
      <.field
        :let={c}
        id={"#{@id}-size"}
        label={dgettext("examples", "Size")}
        description={dgettext("examples", "You can change it later.")}
      >
        <.radio_group {c} value="m" aria-labelledby={"#{c.id}-label"}>
          <:item value="s" label={dgettext("examples", "Small")} />
          <:item value="m" label={dgettext("examples", "Medium")} />
          <:item value="l" label={dgettext("examples", "Large")} />
        </.radio_group>
      </.field>

      <.field :let={c} id={"#{@id}-plan"} label={dgettext("examples", "Plan")} errors={@errors}>
        <.radio_group {c} aria-labelledby={"#{c.id}-label"}>
          <:item value="free" label={dgettext("examples", "Free")} />
          <:item value="pro" label={dgettext("examples", "Pro")} />
        </.radio_group>
      </.field>
    </div>
    """
  end
end
