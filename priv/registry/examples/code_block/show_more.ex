defmodule MojaUI.Examples.CodeBlock.ShowMore do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock

  def title, do: dgettext("examples", "Show more")

  def description,
    do:
      dgettext(
        "examples",
        "A long file opens to its full height, and stays open when the server sends something."
      )

  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0)}

  defp code do
    String.trim_trailing("""
    defmodule Shop.Orders do
      alias Shop.Repo

      def place(customer, items) do
        total = Enum.sum_by(items, & &1.price)

        %Order{customer_id: customer.id, total: total}
        |> Order.changeset(%{items: items})
        |> Repo.insert()
        |> notify()
      end

      defp notify({:ok, order}) do
        Mailer.deliver(order)
        {:ok, order}
      end

      defp notify(error), do: error
    end
    """)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="w-full max-w-xl p-6">
      <.code_block
        id="code-block-more"
        code={code()}
        title="orders.ex"
        icon="file-code"
        line_numbers
        max_lines={8}
        expandable
      />
    </div>
    """
  end
end
