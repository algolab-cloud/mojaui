defmodule MojaUI.Components.AnimatedNumber do
  @moduledoc """
  A number whose digits roll to their new value when it changes.

  Markup and CSS only, no JavaScript. The server renders the new value, and the
  digits that changed roll; the ones that did not stay where they are.

      <.animated_number id="orders" value={@orders} />
      <.animated_number id="total" value={@total} class="text-3xl font-semibold" />
      <.animated_number id="rate" value="98.4%" />

  `value` is a number or the text to show. An integer gets a comma between the
  thousands. Give a decimal number as text, written as you want it read. Only the
  digits 0 to 9 roll; a currency, a comma or a sign stands still.

  A screen reader hears the whole number, never the digits. A change is not
  announced: put the number in a `role="status"` region where it should be.

  The digits are counted from the right, so 99 to 100 rolls the units and the
  tens and adds a digit in front. The `id` is needed for that. The movement takes
  `--motion-slow` and stops under `prefers-reduced-motion`, where the number just
  changes.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "animated_number"

  attr :id, :string, required: true, doc: "The digits' ids derive from it."

  attr :value, :any,
    required: true,
    doc: "An integer, or the text to show, such as `98.4%`. `nil` shows a dash."

  attr :class, :any, default: nil, doc: "The size and weight of the text."
  attr :rest, :global

  def animated_number(assigns) do
    text = text(assigns.value)

    # From the end, and drawn in reverse: a digit added in front is the last element,
    # so a patch moves none of the others. A moved element does not animate.
    marks =
      text
      |> String.graphemes()
      |> Enum.reverse()
      |> Enum.with_index()
      |> Enum.map(fn {mark, at} -> %{at: at, mark: mark, digit: digit(mark)} end)

    assigns = assign(assigns, text: text, marks: marks)

    ~H"""
    <span
      id={@id}
      data-slot="animated-number"
      class={cn(["inline-block whitespace-nowrap tabular-nums", @class])}
      {@rest}
    >
      <span class="sr-only">{@text}</span>
      <span
        id={"#{@id}-marks"}
        aria-hidden="true"
        dir="ltr"
        class="inline-flex h-[1.2em] flex-row-reverse overflow-hidden align-bottom leading-[1.2] select-none"
      >
        <span
          :for={mark <- @marks}
          id={"#{@id}-#{mark.at}#{if mark.digit, do: "d", else: "t"}"}
          class="inline-block"
        >
          <span
            :if={mark.digit}
            data-digit={mark.digit}
            class="flex flex-col transition-[translate] duration-(--motion-slow) ease-enter"
            style={"translate: 0 -#{mark.digit * 10}%"}
          >
            <span :for={n <- 0..9} class="h-[1.2em]">{n}</span>
          </span>
          <span :if={!mark.digit} class="whitespace-pre">{mark.mark}</span>
        </span>
      </span>
    </span>
    """
  end

  defp digit(<<c>>) when c in ?0..?9, do: c - ?0
  defp digit(_mark), do: nil

  defp text(nil), do: "—"
  defp text(n) when is_integer(n) and n < 0, do: "-" <> text(-n)

  # Thousands are grouped with a comma, as in English and Kiswahili.
  defp text(n) when is_integer(n),
    do: n |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ",")

  defp text(value), do: to_string(value)
end
