defmodule MojaUI.Examples.Sortable.Nested do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Sortable

  def title, do: dgettext("examples", "Nested items")

  def description,
    do:
      dgettext(
        "examples",
        "A page takes the pages under it along. Drag sideways, or use the left and right arrow keys, to change how deep it is."
      )

  @impl true
  def update(assigns, socket),
    do: {:ok, socket |> assign(assigns) |> assign_new(:pages, &pages/0)}

  @impl true
  def handle_event("reorder", params, socket),
    do: {:noreply, update(socket, :pages, &reorder(&1, params))}

  defp pages do
    [
      %{id: "home", depth: 0, name: dgettext("examples", "Home")},
      %{id: "products", depth: 0, name: dgettext("examples", "Products")},
      %{id: "solar", depth: 1, name: dgettext("examples", "Solar panels")},
      %{id: "batteries", depth: 1, name: dgettext("examples", "Batteries")},
      %{id: "help", depth: 0, name: dgettext("examples", "Help")},
      %{id: "contact", depth: 1, name: dgettext("examples", "Contact")}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="mx-auto w-full max-w-md">
      <.sortable
        id="pages"
        label={dgettext("examples", "Pages")}
        size="sm"
        max_depth={2}
        on_change="reorder"
        target={@myself}
      >
        <:item :for={page <- @pages} value={page.id} label={page.name} depth={page.depth}>
          <span class="flex items-center gap-2">
            <.icon name="file-text" class="text-muted-foreground" />
            <span class="truncate">{page.name}</span>
          </span>
        </:item>
      </.sortable>
    </div>
    """
  end
end
