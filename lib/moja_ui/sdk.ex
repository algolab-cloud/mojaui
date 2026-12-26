defmodule MojaUI.SDK do
  @moduledoc """
  The wrapper every class C component renders around its UI SDK element.

  A component never writes a `<ui-*>` root by itself. It calls `sdk_root/1`,
  which renders a plain `<div>` that carries the server's state, and puts the
  UI SDK element inside it as the first child marked `data-moja-el`:

      <.sdk_root id={@id} strategy="ignore" value={@value} on_change={@on_change}>
        <ui-select data-moja-el id={"\#{@id}-select"} name={@name}>…</ui-select>
      </.sdk_root>

  The browser side is `runtime.js` (in the `moja_ui` JavaScript package). It
  watches `data-moja-value`, `data-moja-open` and `data-moja-items` on the
  wrapper and writes the element's `value`, `open` or `items` property when it
  differs. A property write fires no UI SDK event, so a value the server sets
  is never sent back to it.

  While a push from the wrapper waits for its answer, a value or an open state
  that arrives is kept back, for it may answer an older press. Once the newest
  push is answered, what the server rendered last is written.

  ## When the server says no

  A server that refuses a press renders the same value as before, so LiveView
  sends no change. An app that handles `on_change` without keeping the value looks
  the same, and there the press must stay. The runtime tells them apart by what it
  has seen: once an answer has brought back a press of this widget, the server
  keeps its value, and from then on an answer that changes nothing puts the
  widget back to it. For the very first press there is nothing to go by. Give
  the component `data-moja-controlled` when the server may refuse that one too:

      <.toggle_group id="day" value={@day} on_change="day" data-moja-controlled>

  ## The two strategies

  LiveView patches the page after every render, and a patch would remove what
  UI SDK wrote into its elements (roles, ARIA attributes, `hidden`, inline
  positions). There are two ways to keep it:

    * `"ignore"`: for **leaf widgets** whose inside is fixed after mount:
      select, dropdown menu, context menu, menubar, tooltip, hover card,
      toggle group, date picker. The wrapper has `phx-update="ignore"`.
      LiveView still updates the wrapper's own `data-*` attributes, which is
      how the server's value and open state reach the element. To change the
      markup inside (other options, other text), change the wrapper's `id`
      so LiveView mounts it again.

    * `"attrs"`: for **containers** whose content the server keeps patching:
      dialog, alert dialog, sheet, drawer, popover, tabs, command. The wrapper
      is patched as usual. Every part inside (every `<ui-*>` part and every
      button or input a part binds) must:

        * have a stable `id` derived from the root id (`"\#{@id}-content"`), and
        * spread `part_attrs/0`, so LiveView leaves alone the attributes
          UI SDK owns (see `ignored_attributes/0`).

      Parts take no server-rendered `style`: UI SDK positions popups with
      inline styles, which `part_attrs/0` protects. Use classes.

  Both strategies were proven in phase 0 (`docs/decisions/M0-01-container-strategy.md`);
  the runtime defines UI SDK's elements only after the LiveView has joined,
  which is what makes `"attrs"` hold.

  ## Ids: the logical id and the wrapper id

  One rule for every class C component: **the wrapper's DOM id may carry a
  remount hash; the component's logical id is always `data-moja-id`.**

  `id` is the caller's id (`"fruit"`). The wrapper renders it unchanged as
  `data-moja-id`, and the runtime sends it in every push (`"id"` in the
  payloads below). An `"ignore"` wrapper whose inside must change passes
  `remount`: any term that changes with what is rendered inside (the options,
  the text, a list of items). The wrapper's DOM id is then
  `"\#{id}-" <> short hash of remount` (`"fruit-1a2b3c"`), so LiveView mounts it
  again when the term changes; `root_id/2` gives the same id. Without
  `remount`, the DOM id is `id`. Ids of the parts inside derive from the
  logical id (`"\#{id}-trigger"`), never from the hashed one, so tests and
  `MojaUI.JS` commands keep the id the caller wrote.

  ## Events

  `on_change` and `on_open_change` take an event name or a
  `%Phoenix.LiveView.JS{}`. The runtime re-sends UI SDK's own events as
  `moja:change` and `moja:open-change` on the wrapper, and pushes to the
  server with these payloads:

      %{"id" => id, "value" => value}   # on_change
      %{"id" => id, "open" => boolean}  # on_open_change

  `id` is the logical id (`data-moja-id`), never the hashed wrapper id.

  An event name becomes `JS.push(name, target: target)`. A `%JS{}` is run as
  it is, with the payload merged into the `value` of each of its `push`
  commands. See `docs/decisions/M1-02-push.md`.
  """

  use Phoenix.Component

  alias Phoenix.LiveView.JS

  @ignored ~w(role aria-* data-* tabindex popover open inert hidden style)

  @doc """
  Renders the wrapper around a UI SDK element. See the moduledoc.

  `value` is a string (atoms and numbers are converted; a list, for a
  multiple choice, is JSON-encoded). `items` is a list of UI SDK list items
  (`%{value: …, label: …}`), JSON-encoded as `{"items": […]}`, or a map
  `%{seq: n, items: […]}` for a server-searched list, whose `seq` echoes the
  client's sequence number so that the runtime can drop stale replies.
  """
  attr :id, :string,
    required: true,
    doc: "The component's logical id, rendered as `data-moja-id` and sent in every push."

  attr :remount, :any,
    default: nil,
    doc:
      "Any term that changes with what is rendered inside. A new value gives the wrapper a " <>
        "new DOM id (`root_id/2`), so LiveView mounts it again. `nil`: the DOM id is `id`."

  attr :strategy, :string,
    required: true,
    values: ~w(ignore attrs),
    doc: ~s("ignore" for leaf widgets, "attrs" for containers.)

  attr :value, :any, default: nil, doc: "The selected value. `nil` means none."
  attr :open, :boolean, default: false, doc: "Whether the widget is open."
  attr :items, :any, default: nil, doc: "List items for the element's `items` property."

  attr :on_change, :any,
    default: nil,
    doc: ~s(Event name or `%JS{}`; receives `%{"id" => id, "value" => value}`.)

  attr :on_open_change, :any,
    default: nil,
    doc: ~s(Event name or `%JS{}`; receives `%{"id" => id, "open" => boolean}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for the pushed events."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def sdk_root(assigns) do
    assigns =
      assigns
      |> assign(:root_id, root_id(assigns.id, assigns.remount))
      |> assign(:phx_update, if(assigns.strategy == "ignore", do: "ignore"))
      |> assign(:encoded_value, encode_value(assigns.value))
      |> assign(:encoded_items, encode_items(assigns.items))
      |> assign(:push_change, to_js(assigns.on_change, assigns.target))
      |> assign(:push_open_change, to_js(assigns.on_open_change, assigns.target))

    ~H"""
    <div
      id={@root_id}
      data-moja-id={@id}
      class={@class}
      data-moja-root={@strategy}
      phx-update={@phx_update}
      data-moja-value={@encoded_value}
      data-moja-open={to_string(@open)}
      data-moja-items={@encoded_items}
      data-moja-on-change={@push_change}
      data-moja-on-open-change={@push_open_change}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc """
  The wrapper's DOM id for a logical `id` and a `remount` term: `id` itself
  when `remount` is `nil`, otherwise `"\#{id}-"` and a short base-36 hash of
  the term.

      iex> MojaUI.SDK.root_id("fruit", nil)
      "fruit"
  """
  @spec root_id(String.t(), term()) :: String.t()
  def root_id(id, nil), do: id

  def root_id(id, remount),
    do: id <> "-" <> (remount |> :erlang.phash2() |> Integer.to_string(36) |> String.downcase())

  @doc """
  The attributes every part of an `"attrs"` widget spreads:
  a `phx-mounted` that calls `JS.ignore_attributes/1` with `ignored_attributes/0`.

      <ui-dialog-content id={"\#{@id}-content"} {MojaUI.SDK.part_attrs()}>
  """
  @spec part_attrs() :: %{String.t() => JS.t()}
  def part_attrs, do: %{"phx-mounted" => JS.ignore_attributes(@ignored)}

  @doc """
  The attributes UI SDK owns on a part, which a patch must not touch.

  Plan 6.1's list plus `style`, which UI SDK uses to position popups
  (`docs/decisions/M0-01-container-strategy.md`).
  """
  @spec ignored_attributes() :: [String.t()]
  def ignored_attributes, do: @ignored

  defp encode_value(nil), do: ""
  defp encode_value(value) when is_binary(value), do: value
  defp encode_value(value) when is_list(value), do: JSON.encode!(Enum.map(value, &to_string/1))
  defp encode_value(value), do: to_string(value)

  defp encode_items(nil), do: ""
  defp encode_items(items) when is_list(items), do: JSON.encode!(%{items: items})

  defp encode_items(%{items: items} = payload) when is_list(items) do
    JSON.encode!(Map.take(payload, [:seq, :items]))
  end

  defp encode_items(%{"items" => items} = payload) when is_list(items) do
    JSON.encode!(Map.take(payload, ["seq", "items"]))
  end

  defp encode_items(other) do
    raise ArgumentError,
          "sdk_root expects items as a list or a map with :items (and :seq), got: #{inspect(other)}"
  end

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)

  defp to_js(other, _target) do
    raise ArgumentError,
          "sdk_root expects on_change and on_open_change as an event name or a %JS{}, got: #{inspect(other)}"
  end
end
