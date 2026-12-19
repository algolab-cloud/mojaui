defmodule MyAppWeb do
  @moduledoc """
  The entrypoint for defining the web interface, as `mix phx.new` writes it,
  without Gettext (trimmed for the installer tests).
  """

  def html do
    quote do
      use Phoenix.Component
      unquote(html_helpers())
    end
  end

  defp html_helpers do
    quote do
      import Phoenix.HTML
      import MyAppWeb.CoreComponents
      alias Phoenix.LiveView.JS
    end
  end

  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
