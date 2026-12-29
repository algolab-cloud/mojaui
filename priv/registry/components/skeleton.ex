defmodule MojaUI.Components.Skeleton do
  @moduledoc """
  A pulsing placeholder that holds the place of content that is still loading.

  Markup only, no JavaScript. It is an empty `div` with a size you give it, so
  it can stand in for a line of text, an avatar or a whole card.

      <.skeleton class="h-4 w-48" />
      <.skeleton class="size-12 rounded-full" />
      <div aria-busy="true" class="space-y-2">
        <.skeleton class="h-4 w-full" />
        <.skeleton class="h-4 w-4/5" />
      </div>

  It is `bg-accent` with `animate-pulse` and `rounded-md`; `animation="wave"` sends a
  light across instead, and `none` keeps it still. Either movement stops under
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

  attr :animation, :string,
    default: "pulse",
    values: ~w(pulse wave none),
    doc: "`pulse` fades in and out, `wave` sends a light across, `none` stays still."

  attr :rest, :global

  def skeleton(assigns) do
    ~H"""
    <div
      data-slot="skeleton"
      class={cn(["rounded-md bg-accent motion-reduce:animate-none", animation(@animation), @class])}
      {@rest}
    />
    """
  end

  defp animation("pulse"), do: "animate-pulse"

  defp animation("wave") do
    "animate-wave [background-image:linear-gradient(100deg,transparent_35%,color-mix(in_oklab,var(--foreground)_12%,transparent)_50%,transparent_65%)] " <>
      "[background-size:200%_100%] bg-no-repeat motion-reduce:[background-image:none]"
  end

  defp animation("none"), do: nil
end
