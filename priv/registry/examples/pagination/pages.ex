defmodule MojaUI.Examples.Pagination.Pages do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Pagination

  def title, do: dgettext("examples", "From a number of pages")

  def description,
    do:
      dgettext(
        "examples",
        "The component works out which pages to show. The arrows stay where they are."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, page: 4, step: 2)}

  @impl true
  def handle_event("page", %{"page" => page}, socket),
    do: {:noreply, assign(socket, :page, String.to_integer(page))}

  def handle_event("step", %{"page" => page}, socket),
    do: {:noreply, assign(socket, :step, String.to_integer(page))}

  defp look("numbers"), do: dgettext("examples", "numbers")
  defp look("segmented"), do: dgettext("examples", "in a tray")
  defp look("compact"), do: dgettext("examples", "short")
  defp look("dots"), do: dgettext("examples", "dots")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full justify-items-center gap-6">
      <.pagination
        :for={variant <- ["numbers", "segmented", "compact"]}
        id={"#{@id}-#{variant}"}
        label={dgettext("examples", "Pages, %{look}", look: look(variant))}
      >
        <.pagination_pages
          page={@page}
          count={12}
          variant={variant}
          size="sm"
          on_page="page"
          target={@myself}
        />
      </.pagination>
      <.pagination
        id={"#{@id}-dots"}
        label={dgettext("examples", "Pages, %{look}", look: look("dots"))}
      >
        <.pagination_pages
          page={@step}
          count={5}
          variant="dots"
          on_page="step"
          target={@myself}
        />
      </.pagination>
    </div>
    """
  end
end
