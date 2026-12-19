defmodule MojaUI.Components.Skeleton do
  @moduledoc """
  A pulsing placeholder that holds the place of content that is still loading.

  Class A: markup only, no JavaScript. It is an empty `div` with a size you give
  it, so it can stand in for a line of text, an avatar or a whole card.

      <.skeleton class="h-4 w-48" />
      <.skeleton class="size-12 rounded-full" />
      <div aria-busy="true" class="space-y-2">
        <.skeleton class="h-4 w-full" />
        <.skeleton class="h-4 w-4/5" />
      </div>

  It is `bg-accent` with `animate-pulse` and `rounded-md`. The pulse stops under
  `prefers-reduced-motion`, leaving the block still. A skeleton has no content, so
  a screen reader reads nothing for it: put `aria-busy="true"` on the region that
  is loading, and say so in words where the wait matters (see the `spinner`).

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "skeleton"

  attr :class, :any, default: nil, doc: "Gives it a size: `h-4 w-48`, `size-12 rounded-full`."
  attr :rest, :global

  def skeleton(assigns) do
    ~H"""
    <div
      data-slot="skeleton"
      class={cn(["animate-pulse rounded-md bg-accent motion-reduce:animate-none", @class])}
      {@rest}
    />
    """
  end
end
