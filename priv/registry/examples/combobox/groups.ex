defmodule MojaUI.Examples.Combobox.Groups do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Combobox

  def title, do: dgettext("examples", "Groups")

  def description,
    do:
      dgettext(
        "examples",
        "Options under headings, from the same shapes options_for_select takes."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs p-6">
      <.combobox
        id="combobox-groups"
        separators
        name="city"
        label={dgettext("examples", "City")}
        placeholder={dgettext("examples", "Choose a city")}
        class="w-full"
        options={[
          {dgettext("examples", "Tanzania"),
           [{"Dar es Salaam", "dar"}, {"Arusha", "arusha"}, {"Dodoma", "dodoma"}]},
          {dgettext("examples", "Kenya"), [{"Nairobi", "nairobi"}, {"Mombasa", "mombasa"}]}
        ]}
      />
    </div>
    """
  end
end
