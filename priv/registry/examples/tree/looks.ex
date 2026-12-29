defmodule MojaUI.Examples.Tree.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tree

  def title, do: dgettext("examples", "Lines, low rows and movement")

  def description,
    do:
      dgettext(
        "examples",
        "A line down each open branch, lower rows for a side panel, and items that come in."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, folder: "letters", open: ["office"])}

  @impl true
  def handle_event("pick", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :folder, value)}

  def handle_event("open", %{"open" => open}, socket),
    do: {:noreply, assign(socket, :open, open)}

  defp items do
    [
      %{
        value: "office",
        label: dgettext("examples", "Office"),
        icon: "folder",
        children: [
          %{value: "letters", label: dgettext("examples", "Letters"), icon: "file"},
          %{value: "invoices", label: dgettext("examples", "Invoices"), icon: "file"},
          %{
            value: "staff",
            label: dgettext("examples", "Staff"),
            icon: "folder",
            children: [
              %{value: "leave", label: dgettext("examples", "Leave requests"), icon: "file"},
              %{value: "contracts", label: dgettext("examples", "Contracts"), icon: "file"}
            ]
          }
        ]
      },
      %{value: "archive", label: dgettext("examples", "Old files"), icon: "file"}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xs">
      <.tree
        id="tree-looks"
        label={dgettext("examples", "Folders")}
        items={items()}
        value={@folder}
        open={@open}
        guides
        size="sm"
        animate
        on_change="pick"
        on_open_change="open"
        target={@myself}
      />
    </div>
    """
  end
end
