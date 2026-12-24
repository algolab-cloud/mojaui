defmodule MojaUI.Examples.Field.Select do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Select

  def title, do: dgettext("examples", "Select")

  def description,
    do: dgettext("examples", "A labelled list of choices.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6 p-6">
      <.field
        :let={c}
        id="field-select"
        name="field-select"
        label={dgettext("examples", "Department")}
      >
        <.select
          {c}
          placeholder={dgettext("examples", "Choose one")}
          options={[
            {dgettext("examples", "Sales"), "sales"},
            {dgettext("examples", "Support"), "support"}
          ]}
        />
      </.field>
    </div>
    """
  end
end
