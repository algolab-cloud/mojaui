defmodule MojaUI.Examples.CodeBlock.Actions do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Buttons in the header")

  def description,
    do:
      dgettext(
        "examples",
        "Your own buttons sit before the copy button. This one wraps the long lines."
      )

  def mount(socket), do: {:ok, assign(socket, tick: 0, wrap: false)}

  def handle_event("wrap", _params, socket),
    do: {:noreply, update(socket, :wrap, &(!&1))}

  defp code do
    String.trim_trailing("""
    $ mix test
    Running ExUnit with seed: 48213, max_cases: 16

      1) test an order without items is refused (Shop.OrdersTest)
         Assertion with == failed, expected {:error, :no_items} and the function returned {:ok, order}

    Finished in 0.4 seconds
    42 tests, 1 failure
    """)
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.code_block id="code-block-actions" code={code()} title="Terminal" icon="terminal" wrap={@wrap}>
        <:actions>
          <.button
            id="code-block-wrap-toggle"
            variant="ghost"
            size="icon-xs"
            label={dgettext("examples", "Wrap long lines")}
            aria-pressed={to_string(@wrap)}
            phx-click="wrap"
            phx-target={@myself}
          >
            <.icon name="text-wrap" />
          </.button>
        </:actions>
      </.code_block>
    </div>
    """
  end
end
