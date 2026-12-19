defmodule MojaUI.Examples.Select.Basic do
  @moduledoc "A test fixture."
  use Phoenix.Component
  use Gettext, backend: MojaUIDocs.Gettext

  def render(assigns) do
    ~H"""
    <p>{dgettext("examples", "Choose a role")}</p>
    """
  end
end
