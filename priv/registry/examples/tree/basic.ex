defmodule MojaUI.Examples.Tree.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Tree

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Folders, one choice")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Folders that open and close, with one choice.")

  # The tick shows that choices and open branches survive the server's patches.
  @impl MojaUIDocs.Example
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, folder: "letters", open: [])}

  # `?open=office,staff` shows those folders open from the first render.
  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    case assigns do
      %{params: %{"open" => open}} -> {:ok, assign(socket, :open, String.split(open, ","))}
      _ -> {:ok, socket}
    end
  end

  @impl true
  def handle_event("pick", %{"value" => value}, socket),
    do: {:noreply, assign(socket, folder: value)}

  def handle_event("reset", _params, socket), do: {:noreply, assign(socket, folder: "letters")}

  def handle_event("open", %{"open" => open}, socket),
    do: {:noreply, assign(socket, open: open)}

  def handle_event("all", _params, socket),
    do: {:noreply, assign(socket, open: ~w(office staff field))}

  defp name(items, value) do
    Enum.find_value(items, fn
      %{value: ^value, label: label} -> label
      %{children: children} -> name(children, value)
      _ -> nil
    end)
  end

  defp items do
    [
      %{
        value: "office",
        label: dgettext("examples", "Office"),
        children: [
          %{value: "letters", label: dgettext("examples", "Letters")},
          %{value: "invoices", label: dgettext("examples", "Invoices")},
          %{
            value: "staff",
            label: dgettext("examples", "Staff"),
            children: [
              %{value: "leave", label: dgettext("examples", "Leave requests")},
              %{value: "contracts", label: dgettext("examples", "Contracts")}
            ]
          }
        ]
      },
      %{
        value: "field",
        label: dgettext("examples", "Field work"),
        children: [%{value: "visits", label: dgettext("examples", "Site visits")}]
      },
      %{value: "archive", label: dgettext("examples", "Old files")}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-3">
      <.tree
        id="tree-basic"
        label={dgettext("examples", "Folders")}
        items={items()}
        value={@folder}
        open={@open}
        on_change="pick"
        on_open_change="open"
        target={@myself}
      />
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Chosen:")} <span id="tree-basic-value">{name(items(), @folder)}</span>
        <span id="tree-basic-tick" class="sr-only">{@tick}</span>
      </p>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Open folders: %{n}", n: length(@open))}
      </p>
      <button
        type="button"
        id="tree-basic-all"
        class="min-h-6 justify-self-start rounded-md text-sm underline underline-offset-4"
        phx-click="all"
        phx-target={@myself}
      >
        {dgettext("examples", "Open all folders")}
      </button>
      <button
        type="button"
        id="tree-basic-reset"
        class="min-h-6 justify-self-start rounded-md text-sm underline underline-offset-4"
        phx-click="reset"
        phx-target={@myself}
      >
        {dgettext("examples", "Back to letters")}
      </button>
    </div>
    """
  end
end
