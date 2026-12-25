defmodule MojaUI.Examples.Tree.Links do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tree

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Pages to go to")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "A tree of pages to go to.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns) |> assign_new(:page, fn -> "settings" end)

    case assigns do
      %{params: %{"page" => page}} -> {:ok, assign(socket, :page, page)}
      _ -> {:ok, socket}
    end
  end

  defp title_of(items, value) do
    Enum.find_value(items, fn
      %{value: ^value, label: label} -> label
      %{children: children} -> title_of(children, value)
      _ -> nil
    end)
  end

  defp items do
    [
      %{
        value: "people",
        label: dgettext("examples", "People"),
        icon: "users",
        children: [
          %{value: "members", label: dgettext("examples", "Members"), patch: "?page=members"},
          %{value: "guests", label: dgettext("examples", "Guests"), patch: "?page=guests"}
        ]
      },
      %{
        value: "settings",
        label: dgettext("examples", "Settings"),
        icon: "settings",
        patch: "?page=settings"
      }
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-3">
      <.tree
        id="tree-links"
        label={dgettext("examples", "Pages")}
        choice="none"
        items={items()}
        value={@page}
      />
      <p id="tree-links-page" class="text-sm text-muted-foreground">
        {dgettext("examples", "Open page: %{page}", page: title_of(items(), @page))}
      </p>
    </div>
    """
  end
end
