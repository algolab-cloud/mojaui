defmodule MojaUI.Components.Empty do
  @moduledoc """
  What a list, a table or a page shows when there is nothing to show yet.

  Markup only, no JavaScript. shadcn/ui new-york v4's `empty` parts: a dashed
  frame with an optional media tile, a title, a line of text and the actions
  that get the person out of the empty state.

      <.empty>
        <.empty_header>
          <.empty_media variant="icon"><.icon name="inbox" class="size-6" /></.empty_media>
          <.empty_title>No messages yet</.empty_title>
          <.empty_description>New messages will show up here.</.empty_description>
        </.empty_header>
        <.empty_content>
          <.button>Write a message</.button>
        </.empty_content>
      </.empty>

  `empty_description` is the line under the title, written as
  the part's content as in `card_description`
  and `dialog_description`. Pass the text through `dgettext`. Links in it are
  underlined.

  `empty_media` has two variants: `default` (no background, for an illustration
  or an avatar group) and `icon`, a `size-10` tile with `rounded-lg bg-muted`
  that sizes an icon inside it to `size-6`. `icon/1` draws `size-4` unless told
  otherwise, which that rule leaves alone, so pass `class="size-6"` to the icon.
  An icon on its own is decorative (`aria-hidden`), so the title carries the
  meaning.

  `variant` gives the area a frame: `outline` (dashed, a place to drop or add
  something) or `muted` (a quiet fill). `size="sm"` takes less room, for a card or a
  column. With `animate` its parts come in one after the other when it first shows, which
  suits a list that has just been emptied:

      <.empty variant="outline" size="sm" animate>…</.empty>

  `empty_media variant="stack"` is a small drawing: your icon on a tile, with two
  more tiles fanned out behind it.

  `empty_title` is a `div`, as in shadcn, not a heading: the page decides the
  heading level. Wrap it or pass `role="heading" aria-level="2"` where a heading
  is wanted.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable; the actions inside it are.
  """
  use MojaUI.Component

  @moja_ui_name "empty"

  @media_variants ~w(default icon stack)

  @frames %{
    "default" => nil,
    "outline" => "border border-dashed",
    "muted" => "bg-muted/50"
  }

  @sizes %{
    "default" => nil,
    "sm" =>
      "gap-4 p-4 md:p-6 [&_[data-slot=empty-description]]:text-xs/relaxed " <>
        "[&_[data-slot=empty-title]]:text-base"
  }

  # The media, the title, the text, then the actions. The waits follow `--motion` too, so
  # nothing is held back when the movement is off.
  @stagger "[&>[data-slot=empty-content]]:animate-enter " <>
             "[&>[data-slot=empty-header]>*]:animate-enter " <>
             "[&>[data-slot=empty-header]>*:nth-child(2)]:[animation-delay:calc(60ms*var(--motion))] " <>
             "[&>[data-slot=empty-header]>*:nth-child(3)]:[animation-delay:calc(120ms*var(--motion))] " <>
             "[&>[data-slot=empty-content]]:[animation-delay:calc(180ms*var(--motion))]"

  @media_styles [
    base:
      "mb-2 flex shrink-0 items-center justify-center [&_svg]:pointer-events-none [&_svg]:shrink-0",
    variants: [
      variant: %{
        "default" => "bg-transparent",
        "icon" =>
          "flex size-10 shrink-0 items-center justify-center rounded-lg bg-muted text-foreground " <>
            "[&_svg:not([class*='size-'])]:size-6",
        "stack" => "relative isolate mx-8 my-2 size-12 text-foreground"
      },
      # The movement itself is `data-hover` in `moja_ui.css`.
      hover: %{"none" => "", "spread" => ""}
    ],
    defaults: [variant: "default", hover: "none"]
  ]

  attr :variant, :string,
    default: "default",
    values: ~w(default outline muted),
    doc: "The frame: none, a dashed line, or a quiet fill."

  attr :size, :string,
    default: "default",
    values: ~w(default sm),
    doc: "`sm` takes less room, for a card or a column."

  attr :animate, :boolean,
    default: false,
    doc: "The parts come in one after the other when it first shows."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def empty(assigns) do
    assigns =
      assign(assigns, :look, [
        fetch!(@frames, :variant, assigns.variant),
        fetch!(@sizes, :size, assigns.size),
        assigns.animate && @stagger
      ])

    ~H"""
    <div
      data-slot="empty"
      class={
        cn([
          "flex min-w-0 flex-1 flex-col items-center justify-center gap-6 rounded-lg border-dashed p-6 text-center text-balance md:p-12",
          @look,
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
  slot :inner_block, required: true, doc: "The media, the title and the description."

  def empty_header(assigns) do
    ~H"""
    <div
      data-slot="empty-header"
      class={cn(["flex max-w-sm flex-col items-center gap-2 text-center", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  defp fetch!(map, name, value) do
    case map do
      %{^value => class} ->
        class

      _ ->
        raise ArgumentError,
              "<.empty> has no #{name} #{inspect(value)}; use one of #{inspect(Map.keys(map))}"
    end
  end

  attr :variant, :string,
    default: "default",
    values: @media_variants,
    doc: "Nothing around it, an `icon` tile, or a `stack` of three tiles with the icon in front."

  attr :hover, :string,
    default: "none",
    values: ~w(none spread),
    doc: "`spread`: the tiles of a `stack` fan out while the pointer is on the empty state."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "An icon, an image or an avatar group."

  def empty_media(%{hover: "spread", variant: variant}) when variant != "stack" do
    raise ArgumentError, "<.empty_media hover=\"spread\"> moves the tiles of variant=\"stack\""
  end

  def empty_media(assigns) do
    assigns = assign(assigns, :classes, cn([variants(@media_styles, assigns), assigns.class]))

    ~H"""
    <div
      data-slot="empty-icon"
      data-variant={@variant}
      data-hover={@hover != "none" && @hover}
      class={@classes}
      {@rest}
    >
      <%= if @variant == "stack" do %>
        <span
          aria-hidden="true"
          class="absolute inset-1 -z-10 -translate-x-6 -rotate-12 rounded-md border bg-muted"
        ></span>
        <span
          aria-hidden="true"
          class="absolute inset-1 -z-10 translate-x-6 rotate-12 rounded-md border bg-muted"
        ></span>
        <span class="flex size-full items-center justify-center rounded-lg border bg-background shadow-sm [&_svg:not([class*='size-'])]:size-6">
          {render_slot(@inner_block)}
        </span>
      <% else %>
        {render_slot(@inner_block)}
      <% end %>
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def empty_title(assigns) do
    ~H"""
    <div data-slot="empty-title" class={cn(["text-lg font-medium tracking-tight", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The line under the title. Links in it are underlined."

  def empty_description(assigns) do
    ~H"""
    <div
      data-slot="empty-description"
      class={
        cn([
          "text-sm/relaxed text-muted-foreground [&>a]:underline [&>a]:underline-offset-4 [&>a:hover]:text-primary",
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
  slot :inner_block, required: true, doc: "The actions, such as a button or a link."

  def empty_content(assigns) do
    ~H"""
    <div
      data-slot="empty-content"
      class={
        cn([
          "flex w-full max-w-sm min-w-0 flex-col items-center gap-4 text-sm text-balance",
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
