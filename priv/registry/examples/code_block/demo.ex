defmodule MojaUI.Examples.CodeBlock.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "A file with marked lines")

  def description,
    do: dgettext("examples", "Colours, line numbers, marked lines and a button of your own.")

  @code """
  def handle_event("send", %{"text" => text}, socket) do
    order = socket.assigns.order

    case Orders.add_note(order, text) do
      {:ok, note} ->
        {:noreply, stream_insert(socket, :notes, note)}

      {:error, changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end
  """

  @impl true
  def mount(socket), do: {:ok, assign(socket, wrap: false, code: String.trim_trailing(@code))}

  @impl true
  def handle_event("wrap", _params, socket),
    do: {:noreply, update(socket, :wrap, &(!&1))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.code_block
        id={"#{@id}-block"}
        code={@code}
        language="elixir"
        title="order_live.ex"
        icon="file-code"
        line_numbers
        highlight_lines={[4, 5, 6]}
        highlight={&MojaUIDocs.Highlight.lines/2}
        wrap={@wrap}
      >
        <:actions>
          <.button
            id={"#{@id}-wrap"}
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
