defmodule MojaUI.Examples.Combobox.Static do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Combobox

  def title, do: dgettext("examples", "Basic")

  def description,
    do: dgettext("examples", "Type to filter a list held in the page.")

  def render(assigns) do
    assigns =
      assign(assigns, :fruits, [
        {dgettext("examples", "Apple"), "apple"},
        {dgettext("examples", "Banana"), "banana"},
        {dgettext("examples", "Mango"), "mango"},
        {dgettext("examples", "Orange"), "orange"},
        {dgettext("examples", "Passion fruit"), "passion"},
        {dgettext("examples", "Pineapple"), "pineapple"}
      ])

    ~H"""
    <div id={@id} class="p-6">
      <.combobox
        id="static-fruit"
        name="fruit"
        label={dgettext("examples", "Fruit")}
        placeholder={dgettext("examples", "Select a fruit")}
        search_placeholder={dgettext("examples", "Search fruits…")}
        empty_text={dgettext("examples", "No fruit found.")}
        options={@fruits}
        class="w-[200px]"
      />
    </div>
    """
  end
end
