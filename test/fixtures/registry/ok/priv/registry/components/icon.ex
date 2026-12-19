defmodule MojaUI.Components.Icon do
  @moduledoc "A test fixture."
  use MojaUI.Component

  attr :name, :string, required: true

  def icon(assigns) do
    ~H"""
    <svg data-icon={@name} aria-hidden="true"></svg>
    """
  end
end
