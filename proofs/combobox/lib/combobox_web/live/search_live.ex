defmodule ComboboxWeb.SearchLive do
  @moduledoc """
  Proof M0-03: a UI SDK combobox behind `phx-update="ignore"`, searched on the
  server.

  Protocol (see `docs/decisions/M0-03-server-search.md`):

    * the hook `.ServerSearch` pushes `search` with `%{"q" => query, "seq" => n}`,
      debounced on the client;
    * the server replies by setting `data-moja-items` on the wrapper to
      `{"seq": n, "items": [...]}`;
    * the runtime seed (`assets/js/moja_runtime_seed.js`) writes `items` to the
      element only when `seq` is not older than the last reply it applied.

  Replies are delayed on purpose so they arrive out of order: by a random 0 to
  600 ms, or by the fixed cycle given in `?delays=600,0` (used by the test that
  must fail without the sequence check).
  """
  use ComboboxWeb, :live_view

  alias Combobox.Names

  @impl true
  def mount(params, _session, socket) do
    locale = if params["locale"] in ~w(en sw), do: params["locale"], else: "en"
    Gettext.put_locale(ComboboxWeb.Gettext, locale)

    {:ok,
     assign(socket,
       locale: locale,
       value: nil,
       value_label: nil,
       payload: encode(0, []),
       texts: texts(),
       delays: parse_delays(params["delays"]),
       reply_count: 0,
       counts: %{validate: 0, search: 0, value_change: 0},
       submitted: nil
     )}
  end

  @impl true
  def handle_event("search", %{"q" => q, "seq" => seq}, socket) when is_integer(seq) do
    delay = next_delay(socket.assigns.delays, socket.assigns.counts.search)
    Process.send_after(self(), {:results, seq, q}, delay)
    {:noreply, bump(socket, :search)}
  end

  def handle_event("validate", params, socket) do
    socket = bump(socket, :validate)

    case {Map.fetch(params, "person"), params["_target"]} do
      {{:ok, value}, _} ->
        value = blank_to_nil(value)
        socket = maybe_changed(socket, value)
        {:noreply, assign(socket, value: value, value_label: Names.label(value))}

      # The combobox submits nothing when its value is cleared.
      {:error, ["person"]} ->
        {:noreply, assign(maybe_changed(socket, nil), value: nil, value_label: nil)}

      {:error, _} ->
        {:noreply, socket}
    end
  end

  def handle_event("save", params, socket) do
    {:noreply, assign(socket, submitted: blank_to_nil(params["person"]) || "")}
  end

  def handle_event("server_set", %{"id" => id}, socket) do
    {:noreply, assign(socket, value: id, value_label: Names.label(id))}
  end

  @impl true
  def handle_info({:results, seq, q}, socket) do
    {:noreply,
     assign(socket,
       payload: encode(seq, Names.search(q)),
       reply_count: socket.assigns.reply_count + 1
     )}
  end

  defp maybe_changed(socket, value) do
    if value != socket.assigns.value, do: bump(socket, :value_change), else: socket
  end

  defp encode(seq, items), do: Jason.encode!(%{seq: seq, items: items})

  defp bump(socket, key), do: update(socket, :counts, &Map.update!(&1, key, fn n -> n + 1 end))

  defp blank_to_nil(""), do: nil
  defp blank_to_nil(v), do: v

  defp parse_delays(nil), do: :random

  defp parse_delays(str) do
    str
    |> String.split(",", trim: true)
    |> Enum.map(&String.to_integer(String.trim(&1)))
    |> case do
      [] -> :random
      list -> list
    end
  end

  defp next_delay(:random, _n), do: :rand.uniform(601) - 1
  defp next_delay(list, n), do: Enum.at(list, rem(n, length(list)))

  defp texts do
    Jason.encode!(%{
      results: dgettext("moja_ui", "%{count} results", count: "{count}"),
      one_result: dgettext("moja_ui", "1 result"),
      no_results: dgettext("moja_ui", "No results"),
      loading: dgettext("moja_ui", "Loading")
    })
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main class="mx-auto max-w-xl space-y-6 p-8" lang={@locale}>
      <h1 class="text-xl font-semibold">Server-searched combobox (M0-03)</h1>

      <form id="person-form" phx-change="validate" phx-submit="save" class="space-y-4">
        <div
          id="person-cb"
          phx-update="ignore"
          phx-hook=".ServerSearch"
          data-moja-root
          data-moja-value={@value}
          data-moja-value-label={@value_label}
          data-moja-items={@payload}
          data-moja-text={@texts}
          data-moja-search="search"
          data-moja-debounce="200"
        >
          <ui-combobox data-moja-el name="person" filter="false" default-value={@value}>
            <div class="flex flex-col gap-2">
              <ui-combobox-label class="text-sm font-medium">
                {dgettext("moja_ui", "Person")}
              </ui-combobox-label>
              <ui-combobox-input>
                <input
                  id="person-input"
                  placeholder={dgettext("moja_ui", "Search people")}
                  class="h-9 w-full rounded-md border border-base-300 px-3 text-sm"
                />
              </ui-combobox-input>
            </div>
            <ui-combobox-content
              hidden
              side-offset="4"
              class="m-0 max-h-72 w-(--anchor-width) overflow-y-auto rounded-md border border-base-300 bg-base-100 p-1 shadow-md"
            >
              <ui-combobox-empty
                id="person-empty"
                class="hidden px-2 py-1.5 text-sm data-empty:not-data-loading:block"
              >
                {dgettext("moja_ui", "No results")}
              </ui-combobox-empty>
              <ui-combobox-list id="person-list"></ui-combobox-list>
            </ui-combobox-content>
            <template>
              <ui-combobox-item class="flex rounded-sm px-2 py-1.5 text-sm data-highlighted:bg-base-200">
              </ui-combobox-item>
            </template>
          </ui-combobox>
        </div>
        <button id="save" type="submit" class="btn btn-sm">Save</button>
      </form>

      <button
        id="server-set"
        type="button"
        class="btn btn-sm"
        phx-click="server_set"
        phx-value-id="p-0042"
      >
        Server: choose p-0042
      </button>

      <dl class="grid grid-cols-2 gap-1 text-sm">
        <dt>value (server)</dt>
        <dd id="server-value">{@value}</dd>
        <dt>validate pushes</dt>
        <dd id="count-validate">{@counts.validate}</dd>
        <dt>value changes pushed</dt>
        <dd id="count-value-change">{@counts.value_change}</dd>
        <dt>search pushes</dt>
        <dd id="count-search">{@counts.search}</dd>
        <dt>replies sent</dt>
        <dd id="count-replies">{@reply_count}</dd>
        <dt>submitted</dt>
        <dd id="submitted">{@submitted}</dd>
      </dl>

      <script :type={Phoenix.LiveView.ColocatedHook} name=".ServerSearch">
        // Pushes the query with a debounce and a sequence number. The reply is
        // applied by the runtime seed's MutationObserver, never by this hook.
        export default {
          mounted() {
            const root = this.el
            const el = root.querySelector("[data-moja-el]")
            const state = window.MojaRuntimeSeed.state(el)
            const wait = Number(root.dataset.mojaDebounce || 200)
            const event = root.dataset.mojaSearch
            let timer = null
            window.MojaRuntimeSeed.sync(root)
            // The query input has no name and is not form data, but its input
            // and change events would still reach the form's phx-change.
            // Stop them at the wrapper; UI SDK listens below it.
            const queryInput = (e) => {
              if (e.target !== el && el.contains(e.target) && e.target.matches("input")) {
                e.stopPropagation()
              }
            }
            root.addEventListener("input", queryInput)
            root.addEventListener("change", queryInput)
            el.addEventListener("querychange", (e) => {
              const { value, reason, composing } = e.detail
              if (composing || reason !== "input-change") return
              clearTimeout(timer)
              el.setAttribute("status", "loading")
              timer = setTimeout(() => {
                state.sent += 1
                this.pushEvent(event, { q: value, seq: state.sent })
              }, wait)
            })
            this.state = state
            this.el_ = el
          },
          // LiveView's form recovery clones the form, and a cloned custom
          // element has no value, so the new LiveView process would render
          // the value empty and the observer would clear the choice. While
          // disconnected the server's value is not trusted; after the rejoin
          // the element re-sends its own value through the form's phx-change.
          disconnected() {
            this.state.stale = true
          },
          reconnected() {
            // The join patch's attribute records are delivered to the observer
            // in a microtask queued before this one, so they are still ignored.
            queueMicrotask(() => {
              this.state.stale = false
              this.el_.dispatchEvent(new Event("input", { bubbles: true }))
            })
          },
        }
      </script>
    </main>
    """
  end
end
