defmodule MojaUI.Examples.Combobox.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Combobox

  def title, do: dgettext("examples", "Disabled")

  def description,
    do: dgettext("examples", "A combobox that cannot be opened.")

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
        id="combobox-disabled"
        name="owner"
        label={dgettext("examples", "Owner")}
        value="amina"
        options={people()}
        disabled
        class="w-full"
      />
    </div>
    """
  end
end
