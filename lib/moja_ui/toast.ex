defmodule MojaUI.Toast do
  @moduledoc """
  Shows a toast from the server, through the `toaster` component (`sonner`).

      socket
      |> MojaUI.Toast.push(dgettext("default", "Saved"),
        description: dgettext("default", "Your changes are live."),
        variant: "success"
      )

  `push/3` is `Phoenix.LiveView.push_event(socket, "moja:toast", payload)` with
  the payload built and checked by `payload/2`. It works from a LiveView and
  from a live component. The toaster's hook listens for the event.

  Options:

    * `:description`: a second line under the title.
    * `:variant`: `"default"`, `"success"`, `"info"`, `"warning"`, `"error"` or
      `"loading"` (atoms work too). A `loading` toast stays until a toast with
      the same `:id` replaces it.
    * `:duration`: milliseconds, or `:infinity`. Without it the toaster's
      `duration` applies.
    * `:id`: a toast with the `id` of one already shown replaces it in place.
    * `:action`: `[label: "Undo", event: "undo"]` (a keyword list or a map),
      with `target:` (a CSS selector inside a live component, for its
      `phx-target`). The button sends `event` with `%{"id" => toast_id}` and
      closes the toast.

  The text is shown as text, never as HTML. Translate it before passing it.
  """

  alias Phoenix.LiveView

  @event "moja:toast"
  @dismiss_event "moja:toast-dismiss"
  @variants ~w(default success info warning error loading)

  @doc "The event name the toaster listens for."
  @spec event() :: String.t()
  def event, do: @event

  @doc """
  Pushes a toast to the page.

  Raises `ArgumentError` for an unknown variant, a bad duration or an action
  without `label` and `event`.
  """
  @spec push(LiveView.Socket.t(), String.t(), keyword()) :: LiveView.Socket.t()
  def push(%LiveView.Socket{} = socket, title, opts \\ []) do
    LiveView.push_event(socket, @event, payload(title, opts))
  end

  @doc """
  Closes the toast with `id`, shown or waiting.
  """
  @spec dismiss(LiveView.Socket.t(), String.t() | atom() | integer()) :: LiveView.Socket.t()
  def dismiss(%LiveView.Socket{} = socket, id) do
    LiveView.push_event(socket, @dismiss_event, %{id: to_string(id)})
  end

  @doc """
  The event payload for a toast, as `push/3` sends it.

      iex> MojaUI.Toast.payload("Saved", variant: :success)
      %{title: "Saved", variant: "success"}
  """
  @spec payload(String.t(), keyword()) :: map()
  def payload(title, opts \\ []) when is_binary(title) and is_list(opts) do
    %{title: title}
    |> put_opt(:description, opts[:description], &text!(:description, &1))
    |> put_opt(:variant, opts[:variant], &variant!/1)
    |> put_opt(:duration, opts[:duration], &duration!/1)
    |> put_opt(:id, opts[:id], &to_string/1)
    |> put_opt(:action, opts[:action], &action!/1)
  end

  defp put_opt(map, _key, nil, _fun), do: map
  defp put_opt(map, key, value, fun), do: Map.put(map, key, fun.(value))

  defp text!(_key, value) when is_binary(value), do: value

  defp text!(key, value),
    do: raise(ArgumentError, "MojaUI.Toast: #{key} must be a string, got: #{inspect(value)}")

  defp variant!(variant) when is_atom(variant), do: variant!(Atom.to_string(variant))
  defp variant!(variant) when variant in @variants, do: variant

  defp variant!(variant) do
    raise ArgumentError,
          "MojaUI.Toast: unknown variant #{inspect(variant)}; expected one of " <>
            Enum.join(@variants, ", ")
  end

  defp duration!(:infinity), do: "infinity"
  defp duration!(ms) when is_integer(ms) and ms > 0, do: ms

  defp duration!(other) do
    raise ArgumentError,
          "MojaUI.Toast: duration must be a positive integer (ms) or :infinity, got: " <>
            inspect(other)
  end

  defp action!(action) when is_list(action), do: action!(Map.new(action))

  defp action!(%{} = action) do
    label = action[:label] || action["label"]
    event = action[:event] || action["event"]
    target = action[:target] || action["target"]

    unless is_binary(label) and label != "" and is_binary(event) and event != "" do
      raise ArgumentError,
            "MojaUI.Toast: an action needs a string label and event, got: " <> inspect(action)
    end

    if target,
      do: %{label: label, event: event, target: to_string(target)},
      else: %{label: label, event: event}
  end

  defp action!(other) do
    raise ArgumentError,
          "MojaUI.Toast: action must be a keyword list or a map, got: " <> inspect(other)
  end
end
