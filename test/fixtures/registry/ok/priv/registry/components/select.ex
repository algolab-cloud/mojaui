defmodule MojaUI.Components.Select do
  @moduledoc "A test fixture."
  use MojaUI.Component, sdk: "0.1.0-beta.26"
  use Gettext, backend: MojaUI.Host.Gettext

  def select(assigns) do
    assigns =
      assigns
      |> assign(:placeholder, dgettext("moja_ui", "Select an option"))
      |> assign(:empty, dgettext("moja_ui", "No \"results\""))
      |> assign(:count, dngettext("moja_ui", "%{count} selected", "%{count} selected", 2))
      |> assign(:other, dgettext("errors", "is invalid"))

    ~H"""
    <button>{@placeholder}</button>
    """
  end
end
