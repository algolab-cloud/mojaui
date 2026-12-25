defmodule MojaUI.Examples.NativeSelect.Groups do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.NativeSelect

  def title, do: dgettext("examples", "With groups")

  def description,
    do: dgettext("examples", "Options under headings.")

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns, :food, [
        {dgettext("examples", "Fruit"),
         [
           {dgettext("examples", "Apple"), "apple"},
           {dgettext("examples", "Banana"), "banana"},
           {dgettext("examples", "Mango"), "mango"}
         ]},
        {dgettext("examples", "Vegetables"),
         [
           {dgettext("examples", "Carrot"), "carrot"},
           {dgettext("examples", "Spinach"), "spinach"}
         ]}
      ])

    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <div class="grid gap-2">
        <.label for={"#{@id}-options"}>{dgettext("examples", "Food, from options")}</.label>
        <.native_select
          id={"#{@id}-options"}
          name="food"
          options={@food}
          prompt={dgettext("examples", "Choose a food")}
        />
      </div>

      <div class="grid gap-2">
        <.label for={"#{@id}-parts"}>{dgettext("examples", "Food, from parts")}</.label>
        <.native_select id={"#{@id}-parts"} name="food_parts">
          <.native_select_optgroup label={dgettext("examples", "Fruit")}>
            <.native_select_option value="apple">
              {dgettext("examples", "Apple")}
            </.native_select_option>
            <.native_select_option value="banana" disabled>
              {dgettext("examples", "Banana, sold out")}
            </.native_select_option>
          </.native_select_optgroup>
          <.native_select_optgroup label={dgettext("examples", "Vegetables")}>
            <.native_select_option value="carrot">
              {dgettext("examples", "Carrot")}
            </.native_select_option>
          </.native_select_optgroup>
        </.native_select>
      </div>
    </div>
    """
  end
end
