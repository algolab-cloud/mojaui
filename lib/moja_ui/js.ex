defmodule MojaUI.JS do
  @moduledoc """
  Commands that open, close, toggle or set the value of a mojaui widget from a
  template, without a round trip to the server.

      <.button phx-click={MojaUI.JS.open("#confirm")}>Delete</.button>

  Each function returns a `%Phoenix.LiveView.JS{}` that dispatches a window
  event (`moja:open`, `moja:close`, `moja:toggle`, `moja:set-value`) on the
  element the selector names. The mojaui runtime finds the widget's root (that
  element, or its closest `[data-moja-root]`) and acts on it.

  The two- and three-argument forms take a `%JS{}` first, so they pipe:

      JS.push("archive") |> MojaUI.JS.close("#confirm")
  """

  alias Phoenix.LiveView.JS

  @doc """
  Opens the widget at `selector`.

      iex> MojaUI.JS.open("#x").ops
      [["dispatch", %{event: "moja:open", to: "#x"}]]
  """
  @spec open(String.t()) :: JS.t()
  def open(selector) when is_binary(selector), do: open(%JS{}, selector)

  @doc "Adds an open command to `js`."
  @spec open(JS.t(), String.t()) :: JS.t()
  def open(%JS{} = js, selector) when is_binary(selector), do: dispatch(js, "moja:open", selector)

  @doc "Closes the widget at `selector`."
  @spec close(String.t()) :: JS.t()
  def close(selector) when is_binary(selector), do: close(%JS{}, selector)

  @doc "Adds a close command to `js`."
  @spec close(JS.t(), String.t()) :: JS.t()
  def close(%JS{} = js, selector) when is_binary(selector),
    do: dispatch(js, "moja:close", selector)

  @doc "Opens the widget at `selector` when it is closed, and closes it when it is open."
  @spec toggle(String.t()) :: JS.t()
  def toggle(selector) when is_binary(selector), do: toggle(%JS{}, selector)

  @doc "Adds a toggle command to `js`."
  @spec toggle(JS.t(), String.t()) :: JS.t()
  def toggle(%JS{} = js, selector) when is_binary(selector),
    do: dispatch(js, "moja:toggle", selector)

  @doc """
  Sets the value of the widget at `selector` in the browser. The value travels
  in the event's `detail` as `%{value: value}`.

      iex> MojaUI.JS.set_value("#role", "owner").ops
      [["dispatch", %{event: "moja:set-value", to: "#role", detail: %{value: "owner"}}]]
  """
  @spec set_value(String.t(), term()) :: JS.t()
  def set_value(selector, value) when is_binary(selector), do: set_value(%JS{}, selector, value)

  @doc "Adds a set-value command to `js`."
  @spec set_value(JS.t(), String.t(), term()) :: JS.t()
  def set_value(%JS{} = js, selector, value) when is_binary(selector) do
    JS.dispatch(js, "moja:set-value", to: selector, detail: %{value: value})
  end

  defp dispatch(js, event, selector), do: JS.dispatch(js, event, to: selector)
end
