defmodule MojaUI.Examples.Combobox.Small do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Combobox

  def title, do: dgettext("examples", "Small")

  def description,
    do: dgettext("examples", "`size=\"sm\"` for toolbars and rows.")

  defp people do
    [
      {"Amina Juma", "amina"},
      {"Baraka Mushi", "baraka"},
      {"Neema Kileo", "neema"},
      {"Juma Salim", "juma"}
    ]
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs p-6">
      <.combobox
        id="combobox-small"
        name="owner"
        size="sm"
        label={dgettext("examples", "Owner")}
        placeholder={dgettext("examples", "Assign to")}
        options={people()}
        class="w-full"
      />
    </div>
    """
  end
end
