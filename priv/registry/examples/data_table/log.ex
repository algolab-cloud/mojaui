defmodule MojaUI.Examples.DataTable.Log do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.DataTable

  @page 20
  @all 70

  def title, do: dgettext("examples", "More rows on scroll")

  def description,
    do:
      dgettext(
        "examples",
        "A log of requests in a stream. The next ones load when the last one comes into view."
      )

  # The server keeps only where it is: the rows live in the page.
  def mount(socket) do
    {:ok, socket |> assign(last: @page, more: "ready") |> stream(:log, rows(1..@page))}
  end

  def handle_event("more", _params, %{assigns: %{last: last}} = socket) when last < @all do
    to = min(last + @page, @all)
    more = if to == @all, do: "end", else: "ready"
    {:noreply, socket |> assign(last: to, more: more) |> stream(:log, rows((last + 1)..to))}
  end

  def handle_event("more", _params, socket), do: {:noreply, socket}

  defp rows(range) do
    for n <- range do
      status = Enum.at([200, 200, 201, 200, 404, 200, 200, 500, 200], rem(n, 9))

      %{
        id: n,
        time: Time.add(~T[14:30:00], -n * 7),
        method: if(status == 201, do: "POST", else: "GET"),
        path: Enum.at(~w(/orders /orders/14 /prices /customers /login), rem(n * 3, 5)),
        status: status,
        ms: rem(n * 37, 180) + 12
      }
    end
  end

  defp color(status) when status >= 500, do: "destructive-soft"
  defp color(status) when status >= 400, do: "warning"
  defp color(_status), do: "secondary"

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.data_table
        id="log"
        label={dgettext("examples", "Requests to the server")}
        rows={@streams.log}
        size="sm"
        scroll_class="max-h-80"
        more={@more}
        on_more="more"
        target={@myself}
      >
        <:col :let={r} label={dgettext("examples", "Path")} mobile="title" class="font-mono text-xs">
          {r.method} {r.path}
        </:col>
        <:col :let={r} label={dgettext("examples", "Time")} class="tabular-nums">
          {Time.to_iso8601(r.time)}
        </:col>
        <:col :let={r} label={dgettext("examples", "Status")}>
          <.badge variant={color(r.status)}>{r.status}</.badge>
        </:col>
        <:col :let={r} label={dgettext("examples", "Milliseconds")} align="end">{r.ms}</:col>
      </.data_table>
    </div>
    """
  end
end
