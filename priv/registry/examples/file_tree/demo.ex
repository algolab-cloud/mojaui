defmodule MojaUI.Examples.FileTree.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Tree

  @files %{
    "lib/shop/orders.ex" => """
     defmodule Shop.Orders do
       def total(order) do
    -    Enum.sum_by(order.lines, & &1.price)
    +    Enum.sum_by(order.lines, &(&1.price * &1.count))
       end
     end
    """,
    "lib/shop/stock.ex" => """
     defmodule Shop.Stock do
    -  def low?(item), do: item.count == 0
    +  def low?(item), do: item.count < item.minimum
     end
    """,
    "test/orders_test.exs" => """
    +test "the total counts every line" do
    +  order = %{lines: [%{price: 500, count: 2}]}
    +  assert Shop.Orders.total(order) == 1000
    +end
    """
  }

  def title, do: dgettext("examples", "Files that were changed")

  def description,
    do: dgettext("examples", "Choose a file in the tree to read it beside it.")

  @impl true
  def mount(socket), do: {:ok, assign(socket, file: "lib/shop/orders.ex")}

  @impl true
  def handle_event("file", %{"value" => file}, socket) when is_map_key(@files, file),
    do: {:noreply, assign(socket, file: file)}

  # A folder was chosen: the file that shows stays.
  def handle_event("file", _params, socket), do: {:noreply, socket}

  defp items do
    [
      %{
        value: "lib",
        label: "lib",
        icon: "folder",
        children: [
          %{
            value: "lib/shop",
            label: "shop",
            icon: "folder",
            children: [
              %{value: "lib/shop/orders.ex", label: "orders.ex", icon: "file-code"},
              %{value: "lib/shop/stock.ex", label: "stock.ex", icon: "file-code"}
            ]
          }
        ]
      },
      %{
        value: "test",
        label: "test",
        icon: "folder",
        children: [
          %{value: "test/orders_test.exs", label: "orders_test.exs", icon: "file-code"}
        ]
      }
    ]
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :code, String.trim_trailing(@files[assigns.file]))

    ~H"""
    <div id={@id} class="grid w-full max-w-2xl items-start gap-4 sm:grid-cols-[13rem_minmax(0,1fr)]">
      <.tree
        id={"#{@id}-tree"}
        label={dgettext("examples", "Changed files")}
        items={items()}
        open={~w(lib lib/shop test)}
        value={@file}
        on_change="file"
        target={@myself}
      />
      <.code_block
        id={"#{@id}-code"}
        title={@file}
        code={@code}
        language="elixir"
        diff
        highlight={&MojaUIDocs.Highlight.lines/2}
      />
    </div>
    """
  end
end
