defmodule MojaUI.Components.Typography do
  @moduledoc """
  Styled text: headings, paragraphs, a quote, a list, inline code and the small
  text styles of an article.

  Class A: markup only, no JavaScript. shadcn/ui's typography page is a set of
  class strings, not a component, so MojaUI turns each one into a function
  component of this one module, all named `typography_*`:

      <.typography_h1>Release notes</.typography_h1>
      <.typography_lead>What changed this month.</.typography_lead>
      <.typography_p>Open the <.typography_code>settings</.typography_code> page.</.typography_p>
      <.typography_list>
        <li>Faster search</li>
        <li>Fewer clicks</li>
      </.typography_list>

  | Function | Element | Use |
  |---|---|---|
  | `typography_h1` to `typography_h4` | `h1` to `h4` | Headings. The level is the element, so pick it for the outline of the page, and not for the size: change the size with `class` |
  | `typography_p` | `p` | A paragraph, with space above it unless it is the first child |
  | `typography_blockquote` | `blockquote` | A quotation, with a rule at the start |
  | `typography_list` | `ul` | A bulleted list; write the `li` items yourself |
  | `typography_code` | `code` | Inline code |
  | `typography_lead` | `p` | The larger, muted opening paragraph |
  | `typography_large` | `div` | A large, semibold line |
  | `typography_small` | `small` | Fine print |
  | `typography_muted` | `p` | Dimmed help text |

  The element is fixed for each function, because the element carries the
  meaning. Every function takes `class`, merged so that yours wins, and `rest`.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "typography"

  # Class strings of shadcn/ui's typography page, in order. Changed on purpose:
  # `ml-6` is `ms-6`, `border-l-2 pl-6` is `border-s-2 ps-6` (logical direction),
  # and the inline code's bare `rounded` is `rounded-xs`, the same 4 px.
  @h1 "scroll-m-20 text-center text-4xl font-extrabold tracking-tight text-balance"
  @h2 "scroll-m-20 border-b pb-2 text-3xl font-semibold tracking-tight first:mt-0"
  @h3 "scroll-m-20 text-2xl font-semibold tracking-tight"
  @h4 "scroll-m-20 text-xl font-semibold tracking-tight"
  @p "leading-7 [&:not(:first-child)]:mt-6"
  @blockquote "mt-6 border-s-2 ps-6 italic"
  @list "my-6 ms-6 list-disc [&>li]:mt-2"
  @code "relative rounded-xs bg-muted px-[0.3rem] py-[0.2rem] font-mono text-sm font-semibold"
  @lead "text-xl text-muted-foreground"
  @large "text-lg font-semibold"
  @small "text-sm leading-none font-medium"
  @muted "text-sm text-muted-foreground"

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def typography_h1(assigns) do
    ~H"""
    <h1 data-slot="typography-h1" class={cn([h1(), @class])} {@rest}>{render_slot(@inner_block)}</h1>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def typography_h2(assigns) do
    ~H"""
    <h2 data-slot="typography-h2" class={cn([h2(), @class])} {@rest}>{render_slot(@inner_block)}</h2>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def typography_h3(assigns) do
    ~H"""
    <h3 data-slot="typography-h3" class={cn([h3(), @class])} {@rest}>{render_slot(@inner_block)}</h3>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def typography_h4(assigns) do
    ~H"""
    <h4 data-slot="typography-h4" class={cn([h4(), @class])} {@rest}>{render_slot(@inner_block)}</h4>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def typography_p(assigns) do
    ~H"""
    <p data-slot="typography-p" class={cn([p(), @class])} {@rest}>{render_slot(@inner_block)}</p>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def typography_blockquote(assigns) do
    ~H"""
    <blockquote data-slot="typography-blockquote" class={cn([blockquote(), @class])} {@rest}>
      {render_slot(@inner_block)}
    </blockquote>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The `li` items."

  def typography_list(assigns) do
    ~H"""
    <ul data-slot="typography-list" class={cn([list(), @class])} {@rest}>
      {render_slot(@inner_block)}
    </ul>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def typography_code(assigns) do
    ~H"""
    <code data-slot="typography-code" class={cn([code(), @class])} {@rest}>{render_slot(@inner_block)}</code>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def typography_lead(assigns) do
    ~H"""
    <p data-slot="typography-lead" class={cn([lead(), @class])} {@rest}>
      {render_slot(@inner_block)}
    </p>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def typography_large(assigns) do
    ~H"""
    <div data-slot="typography-large" class={cn([large(), @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def typography_small(assigns) do
    ~H"""
    <small data-slot="typography-small" class={cn([small(), @class])} {@rest}>{render_slot(
      @inner_block
    )}</small>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def typography_muted(assigns) do
    ~H"""
    <p data-slot="typography-muted" class={cn([muted(), @class])} {@rest}>
      {render_slot(@inner_block)}
    </p>
    """
  end

  defp h1, do: @h1
  defp h2, do: @h2
  defp h3, do: @h3
  defp h4, do: @h4
  defp p, do: @p
  defp blockquote, do: @blockquote
  defp list, do: @list
  defp code, do: @code
  defp lead, do: @lead
  defp large, do: @large
  defp small, do: @small
  defp muted, do: @muted
end
