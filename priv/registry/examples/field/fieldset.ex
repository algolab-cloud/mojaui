defmodule MojaUI.Examples.Field.Fieldset do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Fieldset")

  def description,
    do: dgettext("examples", "Related fields under one legend.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6 p-6">
      <fieldset class="grid gap-4">
        <legend class="mb-1 font-medium">{dgettext("examples", "Address")}</legend>
        <p class="text-sm text-muted-foreground">{dgettext("examples", "Where we deliver.")}</p>
        <.field
          :let={c}
          id="field-set-street"
          name="field-set-street"
          label={dgettext("examples", "Street")}
        >
          <.input {c} autocomplete="street-address" />
        </.field>
        <div class="grid grid-cols-2 gap-4">
          <.field
            :let={c}
            id="field-set-city"
            name="field-set-city"
            label={dgettext("examples", "City")}
          >
            <.input {c} />
          </.field>
          <.field
            :let={c}
            id="field-set-post"
            name="field-set-post"
            label={dgettext("examples", "Postal code")}
          >
            <.input {c} />
          </.field>
        </div>
      </fieldset>
    </div>
    """
  end
end
