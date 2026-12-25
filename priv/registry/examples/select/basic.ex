defmodule MojaUI.Examples.Select.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Select

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Basic")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A styled list of choices under a trigger.")

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns, :fruits, [
        {dgettext("examples", "Apple"), "apple"},
        {dgettext("examples", "Banana"), "banana"},
        {dgettext("examples", "Mango"), "mango"},
        {dgettext("examples", "Orange"), "orange"},
        {dgettext("examples", "Pineapple"), "pineapple"}
      ])

    ~H"""
    <div id={@id} class="p-6">
      <.select
        id="basic-fruit"
        name="fruit"
        label={dgettext("examples", "Fruit")}
        placeholder={dgettext("examples", "Select a fruit")}
        options={@fruits}
        class="w-[180px]"
      />
    </div>
    """
  end
end
