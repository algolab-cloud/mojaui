defmodule MojaUI.Examples.Combobox.Invalid do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Combobox
  import MojaUI.Components.Field

  def title, do: dgettext("examples", "Invalid")

  def description,
    do: dgettext("examples", "The error of a field shows under the button and marks it.")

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
      <.field
        :let={c}
        id="combobox-invalid"
        name="owner"
        label={dgettext("examples", "Owner")}
        errors={[dgettext("examples", "Choose who owns this.")]}
      >
        <.combobox
          {c}
          placeholder={dgettext("examples", "Choose a person")}
          options={people()}
          class="w-full"
        />
      </.field>
    </div>
    """
  end
end
