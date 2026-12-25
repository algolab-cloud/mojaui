defmodule MojaUI.Examples.SidebarFiles.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarFiles
  import MojaUI.Components.CodeBlock

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Files and what changed")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :file, assigns[:query]["file"] || "lib/shop/order.ex")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_files
        id={"#{@id}-app"}
        files={files()}
        current={@file}
        changes={changes()}
        class="h-full min-h-0 [&>main]:overflow-auto"
        sidebar_class="absolute h-full"
      >
        <.code_block id={"#{@id}-code"} title={@file} code={text(@file)} copy={false} />
      </.sidebar_files>
    </div>
    """
  end

  defp text("lib/shop/order.ex") do
    """
    defmodule Shop.Order do
      defstruct [:number, :customer, lines: []]

      def total(order) do
        order.lines
        |> Enum.map(&(&1.price * &1.count))
        |> Enum.sum()
      end

      def paid?(order, received), do: received >= total(order)
    end
    """
  end

  # An example only: a host reads the file here.
  defp text(file), do: "# " <> file <> "\n"

  defp changes do
    [
      %{
        value: "lib/shop/order.ex",
        label: "order.ex",
        state: "modified",
        patch: "?file=lib/shop/order.ex"
      },
      %{
        value: "lib/shop/price.ex",
        label: "price.ex",
        state: "added",
        patch: "?file=lib/shop/price.ex"
      },
      %{value: "lib/shop/tax.ex", label: "tax.ex", state: "deleted", patch: "?file=lib/shop.ex"}
    ]
  end

  defp files do
    [
      %{
        value: "lib",
        label: "lib",
        children: [
          %{
            value: "lib/shop",
            label: "shop",
            children: [
              file("lib/shop", "cart.ex"),
              file("lib/shop", "order.ex"),
              file("lib/shop", "price.ex")
            ]
          },
          file("lib", "shop.ex")
        ]
      },
      %{
        value: "test",
        label: "test",
        children: [file("test", "order_test.exs"), file("test", "price_test.exs")]
      },
      file(nil, "mix.exs"),
      file(nil, "README.md")
    ]
  end

  defp file(folder, name) do
    path = Enum.join(List.wrap(folder) ++ [name], "/")
    %{value: path, label: name, patch: "?file=" <> path}
  end
end
