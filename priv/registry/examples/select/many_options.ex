defmodule MojaUI.Examples.Select.ManyOptions do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Select

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Many options")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A long list scrolls inside its box.")

  @impl true
  def render(assigns) do
    assigns =
      assign(
        assigns,
        :options,
        for(n <- 1..200, do: {dgettext("examples", "Item %{number}", number: n), "item-#{n}"})
      )

    ~H"""
    <div id={@id} class="p-6">
      <.select
        id="many-item"
        name="item"
        label={dgettext("examples", "Item")}
        placeholder={dgettext("examples", "Select an item")}
        options={@options}
        class="w-[200px]"
      />
    </div>
    """
  end
end
