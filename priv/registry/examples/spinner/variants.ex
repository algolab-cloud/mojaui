defmodule MojaUI.Examples.Spinner.Variants do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Spinner

  def title, do: dgettext("examples", "Four signs")

  def description,
    do:
      dgettext(
        "examples",
        "A ring, dots, bars or a grid, in the same sizes and the colour of the text."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid grid-cols-4 items-center justify-items-center gap-x-10 gap-y-6">
      <%= for size <- ["default", "lg", "xl"], variant <- ["ring", "dots", "bars", "grid"] do %>
        <.spinner variant={variant} size={size} />
      <% end %>
    </div>
    """
  end
end
