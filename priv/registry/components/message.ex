defmodule MojaUI.Components.Message do
  @moduledoc """
  One turn in a conversation: an optional avatar, header, bubble and footer.

  Markup only, no JavaScript. The look is shadcn/ui new-york v4's `message` and
  its parts:

      <.message>
        <.message_avatar><.avatar><.avatar_fallback>AR</.avatar_fallback></.avatar></.message_avatar>
        <.message_content>
          <.message_header>Amara · 09:41</.message_header>
          <.bubble><.bubble_content>On my way.</.bubble_content></.bubble>
          <.message_footer>Delivered</.message_footer>
        </.message_content>
      </.message>

  `align="end"` flips the row so the avatar sits at the end and the bubble
  hugs the end edge, the way one's own sent messages do. `message_group`
  packs consecutive messages from the same side closer together (`gap-2`);
  the parent `message_scroller_content` or a plain column gives the wider
  rhythm between turns.

  `message_avatar` is a muted round tile while the avatar image loads. When
  the message has a footer it lifts itself (`-translate-y-8`) so it keeps
  aligning with the bubble rather than the footer's baseline.

  `message_header` and `message_footer` carry speaker, time and status in
  small muted text; they lose their padding over a `variant="ghost"` bubble
  and the footer justifies to the end of an `align="end"` message.

  ## Keyboard

  Pattern: none

  No keys of its own. A message is not focusable; interactive content inside
  a bubble (a link, a button bubble) keeps its own tab order.
  """
  use MojaUI.Component

  @moja_ui_name "message"

  # The class strings of the shadcn/ui new-york v4 `message` registry item
  # (MIT; THIRD_PARTY_NOTICES.md), unchanged.

  attr :id, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "`message` parts."

  @doc """
  A run of messages from the same side, packed closer together.
  """
  def message_group(assigns) do
    ~H"""
    <div
      id={@id}
      data-slot="message-group"
      class={cn(["flex min-w-0 flex-col gap-2", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :id, :string, default: nil

  attr :align, :string,
    default: "start",
    values: ~w(start end),
    doc: "`end` flips the row: avatar last, bubble at the end edge. Sent messages."

  attr :animate, :boolean,
    default: false,
    doc: "Rises into place when it is put in the page, for a message that has just come."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "`message_avatar` and `message_content`."

  @doc """
  One message: avatar and content side by side.
  """
  def message(assigns) do
    ~H"""
    <div
      id={@id}
      data-slot="message"
      data-align={@align}
      class={
        cn([
          "group/message relative flex w-full min-w-0 gap-2 text-sm data-[align=end]:flex-row-reverse",
          @animate && "animate-enter",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "An `avatar`."

  @doc """
  The round tile holding the sender's `avatar`.
  """
  def message_avatar(assigns) do
    ~H"""
    <div
      data-slot="message-avatar"
      class={
        cn([
          "flex w-fit min-w-8 shrink-0 items-center justify-center self-end overflow-hidden " <>
            "rounded-full bg-muted group-has-data-[slot=message-footer]/message:-translate-y-8",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "`message_header`, `bubble` parts and `message_footer`."

  @doc """
  The column of bubbles, headers and footers next to the avatar.
  """
  def message_content(assigns) do
    ~H"""
    <div
      data-slot="message-content"
      class={
        cn([
          "flex w-full min-w-0 flex-col gap-2.5 wrap-break-word " <>
            "group-data-[align=end]/message:*:data-slot:self-end",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "Speaker, time, context — small muted text."

  @doc """
  Small muted text above the bubble: speaker and time.
  """
  def message_header(assigns) do
    ~H"""
    <div
      data-slot="message-header"
      class={
        cn([
          "flex max-w-full min-w-0 items-center px-3 text-xs font-medium text-muted-foreground " <>
            "group-has-data-[variant=ghost]/message:px-0",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "Time, status — small muted text under the bubble."

  @doc """
  Small muted text under the bubble: time and status.
  """
  def message_footer(assigns) do
    ~H"""
    <div
      data-slot="message-footer"
      class={
        cn([
          "flex max-w-full min-w-0 items-center px-3 text-xs font-medium text-muted-foreground " <>
            "group-has-data-[variant=ghost]/message:px-0 group-data-[align=end]/message:justify-end",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end
end
