defmodule MojaUI.Examples.Pagination.Patch do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Pagination

  @total 10

  @impl true
  def title, do: dgettext("examples", "Driven by the URL")

  @impl true
  def description,
    do:
      dgettext(
        "examples",
        "The page number lives in the address and the links patch the LiveView."
      )

  # The page lives in the URL: `?page=3`. The links `patch`, the LiveView gets
  # the new query and passes it down as `query`, and no page reloads.
  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)
    query = socket.assigns[:query] || %{}
    {:ok, assign(socket, query: query, page: page(query["page"]))}
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :total, @total)

    ~H"""
    <div id={@id} class="flex flex-col gap-4 p-6">
      <p id="patch-status" class="text-center text-sm text-muted-foreground" aria-live="polite">
        {dgettext("examples", "Page %{page} of %{total}", page: @page, total: @total)}
      </p>
      <.pagination>
        <.pagination_content>
          <.pagination_item>
            <.pagination_previous patch={url(@query, @page - 1)} disabled={@page <= 1} />
          </.pagination_item>
          <.pagination_item :for={entry <- window(@page, @total)}>
            <.pagination_ellipsis :if={entry == :gap} />
            <.pagination_link
              :if={entry != :gap}
              patch={url(@query, entry)}
              current={entry == @page}
            >
              {entry}
            </.pagination_link>
          </.pagination_item>
          <.pagination_item>
            <.pagination_next patch={url(@query, @page + 1)} disabled={@page >= @total} />
          </.pagination_item>
        </.pagination_content>
      </.pagination>
    </div>
    """
  end

  defp page(value) do
    case Integer.parse(to_string(value)) do
      {n, ""} when n in 1..@total -> n
      _ -> 1
    end
  end

  # The first and last page, the current one and its neighbours, and a gap
  # wherever pages are left out.
  defp window(page, total) do
    pages =
      [1, page - 1, page, page + 1, total]
      |> Enum.filter(&(&1 in 1..total))
      |> Enum.uniq()
      |> Enum.sort()

    pages
    |> Enum.chunk_every(2, 1)
    |> Enum.flat_map(fn
      [a, b] when b - a > 2 -> [a, :gap]
      [a, b] when b - a == 2 -> [a, a + 1]
      [a, _] -> [a]
      [a] -> [a]
    end)
  end

  # A query-only link: it keeps the theme and the language of the page.
  defp url(query, page) do
    "?" <> URI.encode_query(Map.put(Map.take(query, ~w(theme locale)), "page", page))
  end
end
