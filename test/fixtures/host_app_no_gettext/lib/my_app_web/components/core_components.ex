defmodule MyAppWeb.CoreComponents do
  @moduledoc """
  The core components `mix phx.new` writes, trimmed to their heads for the
  installer tests: only the function names matter here.
  """
  use Phoenix.Component

  alias Phoenix.LiveView.JS

  attr :flash, :map, default: %{}
  attr :kind, :atom, values: [:info, :error]

  def flash(assigns), do: ~H""

  attr :rest, :global

  def button(%{rest: rest} = assigns) do
    _ = rest
    ~H""
  end

  attr :field, Phoenix.HTML.FormField

  def input(%{field: %Phoenix.HTML.FormField{}} = assigns), do: ~H""
  def input(assigns), do: ~H""

  slot :inner_block, required: true

  def header(assigns), do: ~H""

  attr :name, :string, required: true

  def icon(%{name: "hero-" <> _} = assigns), do: ~H""

  def show(js \\ %JS{}, selector), do: JS.show(js, to: selector)

  def hide(js \\ %JS{}, selector), do: JS.hide(js, to: selector)

  def translate_error({msg, _opts}), do: msg
end
