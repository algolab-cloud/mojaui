defmodule MojaUI.Components.HoverCard do
  @moduledoc """
  A preview of what a link leads to, such as a person's profile, for someone
  who rests the pointer on the link or tabs to it.

  Built on UI SDK's `ui-hover-card`. Shapes and classes are shadcn/ui new-york
  v4's.

      <.hover_card id="author-card">
        <.hover_card_trigger>
          <.link navigate="/people/amani">@amani</.link>
        </.hover_card_trigger>
        <.hover_card_content>
          <p class="text-sm font-semibold">Amani Mushi</p>
          <p class="text-sm">Designs forms and writes about them.</p>
        </.hover_card_content>
      </.hover_card>

  `hover_card_trigger` wraps the caller's own link, which stays a link:
  pressing it follows it. The card opens when the pointer rests on the link for
  `delay` ms, or when keyboard focus stays on it as long, and closes
  `close_delay` ms after the pointer leaves both the link and the card. The
  pointer can cross the gap onto the card without closing it. `Escape` closes
  it and leaves focus on the link.

  The card sits under the link (`side="bottom"`), its start edge lined up with
  the link's (`align="start"`), 4 px away (`side_offset`).

  `size` on the content is its width and its space: `sm` for a line or two, `default`,
  or `lg` for a profile with a picture.

  The wrapper is `phx-update="ignore"`, so a patch never strips what UI SDK
  wrote. When the server changes what is inside, the wrapper's id carries a
  short hash of it, so LiveView mounts the widget again. The element keeps
  `id={@id}`, so `MojaUI.JS.open("#author-card")` and tests use the id you
  wrote.

  A hover card only adds a preview. Touch screens have no hover and a screen
  reader may never open it, so everything in it must also be on the page the
  link goes to. Use a popover for content someone must reach.

  ## Keyboard

  Pattern: none (a link with a preview)

  | Key | Action |
  |---|---|
  | `Tab` | On the link: opens the card after `delay`. With the card open: moves into it |
  | `Enter` | Follows the link |
  | `Escape` | Closes the card. Focus stays on the link |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  import MojaUI.SDK, only: [sdk_root: 1]

  @moja_ui_name "hover_card"

  # Class strings of the shadcn/ui new-york v4 `hover-card` registry item, in
  # order. Changed on purpose, as in the popover: no `outline-hidden` (D7);
  # UI SDK's `--transform-origin`; transitions on `data-starting-style` and
  # `data-ending-style` in place of tw-animate-css; `m-0` against the top
  # layer's `margin: auto`.
  @content "z-50 m-0 w-64 origin-(--transform-origin) rounded-md border bg-popover p-4 " <>
             "text-popover-foreground shadow-md transition-[opacity,scale] duration-(--motion-fast) ease-enter " <>
             "data-starting-style:scale-95 data-starting-style:opacity-0 " <>
             "data-ending-style:scale-95 data-ending-style:opacity-0 " <>
             "motion-reduce:transition-none"

  @sizes %{
    "sm" => "w-52 p-3 text-sm",
    "default" => nil,
    "lg" => "w-80 max-w-[calc(100vw-1rem)] p-5"
  }

  attr :id, :string,
    required: true,
    doc: "The card's id. The element keeps it; the wrapper adds a hash."

  attr :open, :boolean,
    default: false,
    doc: "Whether the card is open. The server owns it; changing it sends no event back."

  attr :on_open_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person opens or closes it: `%{"id" => id, "open" => boolean}`.|

  attr :target, :any, default: nil, doc: "`phx-target` for `on_open_change`."

  attr :delay, :integer,
    default: 700,
    doc:
      "Milliseconds the pointer rests on the link, or focus stays on it, before the card opens (shadcn's 700)."

  attr :close_delay, :integer,
    default: 300,
    doc: "Milliseconds before the card closes once the pointer leaves the link and the card."

  attr :class, :any, default: nil, doc: "Merged after `inline-flex` on the wrapper."
  attr :rest, :global, doc: "Spread on the wrapper."
  slot :inner_block, required: true, doc: "`hover_card_trigger` and `hover_card_content`."

  def hover_card(assigns) do
    ~H"""
    <% inner = render_slot(@inner_block) %>
    <.sdk_root
      id={@id}
      remount={content_key(inner)}
      strategy="ignore"
      open={@open}
      on_open_change={@on_open_change}
      target={@target}
      class={cn(["inline-flex", @class])}
      {@rest}
    >
      <ui-hover-card data-moja-el id={@id} delay={@delay} close-delay={@close_delay}>
        {inner}
      </ui-hover-card>
    </.sdk_root>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "The caller's own link (`<.link>` or `<a href>`), which stays a link."

  def hover_card_trigger(assigns) do
    ~H"""
    <ui-hover-card-trigger class={@class} {@rest}>{render_slot(@inner_block)}</ui-hover-card-trigger>
    """
  end

  attr :side, :string,
    default: "bottom",
    values: ~w(top right bottom left),
    doc: "The link's edge it opens on. It flips to the other side when there is no room."

  attr :align, :string,
    default: "start",
    values: ~w(start center end),
    doc: "How it lines up with the link along that edge. `start` and `end` follow `dir`."

  attr :side_offset, :integer, default: 4, doc: "Pixels between the link and the card."

  attr :align_offset, :integer, default: 0, doc: "Moves it along that edge, in px."

  attr :size, :string,
    default: "default",
    values: ~w(sm default lg),
    doc: "The width and the space inside: 13, 16 or 20rem wide."

  attr :class, :any, default: nil, doc: "Merged with the card's classes; yours win (`w-80`)."
  attr :rest, :global
  slot :inner_block, required: true

  def hover_card_content(assigns) do
    unless is_map_key(@sizes, assigns.size) do
      raise ArgumentError,
            "<.hover_card_content> has no size #{inspect(assigns.size)}; use sm, default or lg"
    end

    assigns = assign(assigns, :content, [@content, @sizes[assigns.size]])

    ~H"""
    <ui-hover-card-content
      hidden
      side={@side}
      align={@align}
      align-offset={@align_offset}
      side-offset={@side_offset}
      class={cn([@content, @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-hover-card-content>
    """
  end

  # The rendered content, as sdk_root's `remount` term: a change gives the
  # wrapper a new DOM id, so LiveView mounts the widget again (UI SDK's
  # elements are not patched).
  defp content_key(inner) do
    inner
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
  end
end
