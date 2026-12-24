defmodule MojaUI.Examples.Select.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Select

  def title, do: dgettext("examples", "Disabled")

  def description,
    do: dgettext("examples", "The whole select or one choice can be off.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap gap-4">
      <.select
        id={"#{@id}-off"}
        name="off"
        label={dgettext("examples", "Branch")}
        placeholder={dgettext("examples", "Branch")}
        options={[]}
        disabled
        class="w-44"
      />
      <.select
        id={"#{@id}-one"}
        name="one"
        label={dgettext("examples", "Delivery")}
        placeholder={dgettext("examples", "Delivery")}
        class="w-44"
      >
        <.select_item value="standard">{dgettext("examples", "Standard")}</.select_item>
        <.select_item value="express" disabled>
          {dgettext("examples", "Express, not available")}
        </.select_item>
      </.select>
    </div>
    """
  end
end
