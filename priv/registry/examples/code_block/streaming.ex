defmodule MojaUI.Examples.CodeBlock.Streaming do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CodeBlock
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Text that streams in")

  def description,
    do:
      dgettext(
        "examples",
        "The server adds a little every second. The end stays in view while it grows."
      )

  def tick?, do: true

  @text """
  defmodule Greeter do
    @greetings ~w(Habari Hujambo Karibu)

    def hello(name) do
      greeting = Enum.random(@greetings)
      "\#{greeting}, \#{name}!"
    end

    def goodbye(name) do
      "Kwaheri, \#{name}!"
    end
  end
  """

  @step 45

  def mount(socket), do: {:ok, assign(socket, tick: 0, from: 0)}

  def handle_event("again", _params, socket),
    do: {:noreply, assign(socket, :from, socket.assigns.tick)}

  def render(assigns) do
    text = String.trim_trailing(@text)
    length = (assigns.tick - assigns.from + 1) * @step

    assigns =
      assign(assigns, code: String.slice(text, 0, length), done: length >= String.length(text))

    ~H"""
    <div id={@id} class="flex w-full max-w-xl flex-col items-start gap-3 p-6">
      <.code_block
        id="code-block-streaming"
        class="w-full"
        code={@code}
        title="greeter.ex"
        line_numbers
        max_lines={8}
        streaming={!@done}
      />
      <.button
        id="code-block-again"
        variant="outline"
        size="sm"
        disabled={!@done}
        phx-click="again"
        phx-target={@myself}
      >
        {dgettext("examples", "Play again")}
      </.button>
    </div>
    """
  end
end
