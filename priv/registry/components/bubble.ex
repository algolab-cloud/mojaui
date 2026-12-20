defmodule MojaUI.Components.Bubble do
  @moduledoc """
  The coloured pill a chat message is written on.

  Class A: markup only, no JavaScript. The look is shadcn/ui new-york v4's
  `bubble` and its parts:

      <.bubble>
        <.bubble_content>On my way.</.bubble_content>
        <.bubble_reactions>👍</.bubble_reactions>
      </.bubble>

  A bubble is as wide as its content up to 80 % of the column. Inside a
  `message` with `align="end"` — or with its own `align="end"` — it sits at
  the end edge; `variant="ghost"` ignores the width cap so the text can span
  the column.

  `variant` is `default` (primary), `secondary`, `muted`, `tinted` (a light
  wash of the primary colour), `outline`, `ghost` (no pill at all, for long
  text that should read like a paragraph) and `destructive`.

  `bubble_content` is the pill itself. With `navigate`, `patch` or `href` it
  renders a link, with `type` a button — the whole pill becomes the click
  target, for quick replies and similar. `bubble_reactions` is a small pill
  of emoji or buttons pinned to a corner of the bubble (`side` `top` or
  `bottom`, `align` `start` or `end`); it drops its own padding when the
  children are buttons.

  `bubble_group` is for bubbles without the rest of a message — a run of
  pills, for instance in a picker.

  ## Keyboard

  Pattern: none

  No keys of its own. A bubble that is a link or a button is reached with
  `Tab` and activated with `Enter` or `Space`, like any link or button.
  """
  use MojaUI.Component

  @moja_ui_name "bubble"

  attr :id, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "`bubble` parts."

  @doc "A run of bubbles without a `message`."
  def bubble_group(assigns) do
    ~H"""
    <div id={@id} data-slot="bubble-group" class={cn(["flex min-w-0 flex-col gap-2", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  # The class strings of the shadcn/ui new-york v4 `bubble` registry item
  # (MIT; THIRD_PARTY_NOTICES.md). `[button]:text-left` is written
  # `[button]:text-start` and the reactions' `left-3`/`right-3` `start-3`/`end-3`
  # (CONVENTIONS.md, "Logical direction").
  # Removed on purpose (CONVENTIONS.md, "Focus"): `[button,a]:outline-none`,
  # `[button,a]:focus-visible:border-ring`, `[button,a]:focus-visible:ring-3`
  # and `[button,a]:focus-visible:ring-ring/50` on the content — `moja_ui.css`
  # draws one outline for every `:focus-visible` element.
  @styles [
    base:
      "group/bubble relative flex w-fit max-w-[80%] min-w-0 flex-col gap-1 " <>
        "group-data-[align=end]/message:self-end data-[align=end]:self-end " <>
        "data-[variant=ghost]:max-w-full",
    variants: [
      variant: %{
        "default" =>
          "*:data-[slot=bubble-content]:bg-primary *:data-[slot=bubble-content]:text-primary-foreground " <>
            "[&>[data-slot=bubble-content]:is(button,a):hover]:bg-primary/80",
        "secondary" =>
          "*:data-[slot=bubble-content]:bg-secondary *:data-[slot=bubble-content]:text-secondary-foreground " <>
            "[&>[data-slot=bubble-content]:is(button,a):hover]:bg-[color-mix(in_oklch,var(--secondary),var(--foreground)_5%)]",
        "muted" =>
          "*:data-[slot=bubble-content]:bg-muted " <>
            "[&>[data-slot=bubble-content]:is(button,a):hover]:bg-[color-mix(in_oklch,var(--muted),var(--foreground)_5%)]",
        "tinted" =>
          "*:data-[slot=bubble-content]:bg-[oklch(from_var(--primary)_0.93_calc(c*0.4)_h)] " <>
            "*:data-[slot=bubble-content]:text-foreground " <>
            "dark:*:data-[slot=bubble-content]:bg-[oklch(from_var(--primary)_0.3_calc(c*0.4)_h)] " <>
            "[&>[data-slot=bubble-content]:is(button,a):hover]:bg-[oklch(from_var(--primary)_0.88_calc(c*0.5)_h)] " <>
            "dark:[&>[data-slot=bubble-content]:is(button,a):hover]:bg-[oklch(from_var(--primary)_0.35_calc(c*0.5)_h)]",
        "outline" =>
          "*:data-[slot=bubble-content]:border-border *:data-[slot=bubble-content]:bg-background " <>
            "[&>[data-slot=bubble-content]:is(button,a):hover]:bg-muted " <>
            "[&>[data-slot=bubble-content]:is(button,a):hover]:text-foreground " <>
            "dark:[&>[data-slot=bubble-content]:is(button,a):hover]:bg-input/30",
        "ghost" =>
          "border-none *:data-[slot=bubble-content]:rounded-none " <>
            "*:data-[slot=bubble-content]:bg-transparent *:data-[slot=bubble-content]:p-0 " <>
            "[&>[data-slot=bubble-content]:is(button,a):hover]:bg-muted " <>
            "[&>[data-slot=bubble-content]:is(button,a):hover]:text-foreground " <>
            "dark:[&>[data-slot=bubble-content]:is(button,a):hover]:bg-muted/50",
        # `text-destructive` on its own 10 % tint is under 4.5:1 in the light theme.
        "destructive" =>
          "*:data-[slot=bubble-content]:bg-destructive/10 " <>
            "*:data-[slot=bubble-content]:text-[color-mix(in_oklab,var(--destructive)_80%,var(--foreground))] " <>
            "dark:*:data-[slot=bubble-content]:bg-destructive/20 " <>
            "[&>[data-slot=bubble-content]:is(button,a):hover]:bg-destructive/20 " <>
            "dark:[&>[data-slot=bubble-content]:is(button,a):hover]:bg-destructive/30"
      }
    ],
    defaults: [variant: "default"]
  ]

  @doc """
  The `bubble` class string for `variant` — for layouts that style their own
  pill element instead of using `bubble_content`.
  """
  @spec bubble_variants(keyword() | map()) :: String.t()
  def bubble_variants(opts \\ []), do: variants(@styles, opts)

  attr :id, :string, default: nil

  attr :variant, :string,
    default: "default",
    values: ~w(default secondary muted tinted outline ghost destructive)

  attr :align, :string,
    default: "start",
    values: ~w(start end),
    doc: "`end` pins the bubble to the end edge of the column."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "`bubble_content` and `bubble_reactions`."

  @doc "The pill."
  def bubble(assigns) do
    assigns = assign(assigns, :classes, cn([variants(@styles, assigns), assigns.class]))

    ~H"""
    <div
      id={@id}
      data-slot="bubble"
      data-variant={@variant}
      data-align={@align}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :navigate, :string, default: nil, doc: "Renders a link that navigates (a new LiveView)."
  attr :patch, :string, default: nil, doc: "Renders a link that patches the current LiveView."
  attr :href, :string, default: nil, doc: "Renders a plain link."

  attr :type, :string,
    default: nil,
    doc: "Renders a `<button>` of this type (`button`, `submit`, `reset`) instead of a `div`."

  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(download target rel hreflang referrerpolicy),
    doc: "Spread on the `div`, the link or the button: `phx-click`, `aria-*`."

  slot :inner_block,
    required: true,
    doc: "The message text."

  @doc """
  The pill itself: the rounded, coloured part the text sits in.
  """
  def bubble_content(assigns) do
    link_attrs =
      for {key, value} <- [navigate: assigns.navigate, patch: assigns.patch, href: assigns.href],
          value != nil,
          do: {key, value}

    if assigns.type != nil and assigns.type not in ~w(button submit reset) do
      raise ArgumentError,
            "bubble_content :type must be one of \"button\", \"submit\", \"reset\"; " <>
              "got: #{inspect(assigns.type)}"
    end

    assigns =
      assigns
      |> assign(:link_attrs, link_attrs)
      |> assign(
        :classes,
        cn([
          "w-fit max-w-full min-w-0 overflow-hidden rounded-xl border border-transparent " <>
            "px-3 py-2 text-sm leading-relaxed wrap-break-word " <>
            "group-data-[align=end]/bubble:self-end [button]:text-start [button,a]:transition-colors",
          assigns.class
        ])
      )

    markup(assigns)
  end

  defp markup(%{link_attrs: [_ | _]} = assigns) do
    ~H"""
    <.link {@link_attrs} data-slot="bubble-content" class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </.link>
    """
  end

  defp markup(%{type: type} = assigns) when is_binary(type) do
    ~H"""
    <button type={@type} data-slot="bubble-content" class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </button>
    """
  end

  defp markup(assigns) do
    ~H"""
    <div data-slot="bubble-content" class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  @reaction_styles [
    base:
      "absolute z-10 flex w-fit shrink-0 items-center justify-center gap-1 rounded-full " <>
        "bg-muted px-1.5 py-0.5 text-sm ring-3 ring-card has-[button]:p-0",
    variants: [
      side: %{
        "top" => "top-0 -translate-y-3/4",
        "bottom" => "bottom-0 translate-y-3/4"
      },
      align: %{
        "start" => "start-3",
        "end" => "end-3"
      }
    ],
    defaults: [side: "bottom", align: "end"]
  ]

  attr :side, :string,
    default: "bottom",
    values: ~w(top bottom),
    doc: "The bubble edge the reactions overlap."

  attr :align, :string,
    default: "end",
    values: ~w(start end),
    doc: "The corner the reactions pin to."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "Emoji, or `button`s of emoji."

  @doc "A small pill of reactions pinned to a corner of the bubble."
  def bubble_reactions(assigns) do
    assigns = assign(assigns, :classes, cn([variants(@reaction_styles, assigns), assigns.class]))

    ~H"""
    <div
      data-slot="bubble-reactions"
      data-align={@align}
      data-side={@side}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end
end
