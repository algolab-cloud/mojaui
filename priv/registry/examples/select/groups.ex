defmodule MojaUI.Examples.Select.Groups do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Select

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Groups")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Choices under headings.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.select
        id="groups-food"
        name="food"
        label={dgettext("examples", "Food")}
        placeholder={dgettext("examples", "Select a food")}
        class="w-[200px]"
      >
        <.select_group>
          <.select_label>{dgettext("examples", "Fruits")}</.select_label>
          <.select_item value="apple">{dgettext("examples", "Apple")}</.select_item>
          <.select_item value="banana">{dgettext("examples", "Banana")}</.select_item>
          <.select_item value="mango" disabled>{dgettext("examples", "Mango")}</.select_item>
        </.select_group>
        <.select_separator />
        <.select_group>
          <.select_label>{dgettext("examples", "Vegetables")}</.select_label>
          <.select_item value="carrot">{dgettext("examples", "Carrot")}</.select_item>
          <.select_item value="spinach">{dgettext("examples", "Spinach")}</.select_item>
          <.select_item value="tomato">{dgettext("examples", "Tomato")}</.select_item>
        </.select_group>
      </.select>
    </div>
    """
  end
end
