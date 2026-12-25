defmodule MojaUI.Examples.NativeSelect.WithField do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input
  import MojaUI.Components.NativeSelect

  def title, do: dgettext("examples", "In a field")

  def description,
    do: dgettext("examples", "In a field, with its error.")

  @impl true
  def render(assigns) do
    assigns =
      assigns
      |> assign(:errors, [dgettext("examples", "Choose a country.")])
      |> assign(:countries, [
        {dgettext("examples", "Kenya"), "ke"},
        {dgettext("examples", "Tanzania"), "tz"},
        {dgettext("examples", "Uganda"), "ug"}
      ])

    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-8">
      <.field :let={c} id={"#{@id}-name"} label={dgettext("examples", "Name")}>
        <.input {c} name="name" />
      </.field>

      <.field
        :let={c}
        id={"#{@id}-home"}
        label={dgettext("examples", "Home country")}
        description={dgettext("examples", "Where you live now.")}
      >
        <.native_select {c} name="home" value="tz" options={@countries} />
      </.field>

      <.field
        :let={c}
        id={"#{@id}-work"}
        label={dgettext("examples", "Work country")}
        errors={@errors}
      >
        <.native_select
          {c}
          name="work"
          options={@countries}
          prompt={dgettext("examples", "Choose a country")}
        />
      </.field>
    </div>
    """
  end
end
