defmodule MojaUI.Components.Badge do
  @moduledoc """
  A small label that tags something: a count, a category, a state word.

  Markup only, no JavaScript. It renders a `<span>`, or a link when `navigate`,
  `patch` or `href` is given, with the same classes. The variants are shadcn/ui
  new-york v4's. Its corners are `rounded-sm` (6 px at the default `--radius`),
  where shadcn's are fully round, so they follow the corners of your theme.

      <.badge>New</.badge>
      <.badge variant="secondary">Draft</.badge>
      <.badge variant="destructive">Overdue</.badge>
      <.badge variant="outline"><.icon name="circle-check" />Verified</.badge>
      <.badge navigate="/payments?filter=late">Late</.badge>

  The badge has no colours of its own for product states. A "paid" or "pending"
  word is a plain `variant` with your text in it, so the library stays free of
  any one product's vocabulary. A badge that is a link is focusable and takes
  the focus outline of the theme; an icon inside is `size-3`.

  The text sits on a line as tall as the type (`text-xs`, 16 px), with no
  clipping box tighter than that, so the tails of letters such as g, j, p, q and
  y are never cut off.

  ## Keyboard

  Pattern: none

  No keys of its own. A badge that is a link is reached with `Tab` and followed
  with `Enter`.
  """
  use MojaUI.Component

  @moja_ui_name "badge"

  # The class strings of the shadcn/ui new-york v4 `badge` registry item, in
  # order, with `rounded-sm` for `rounded-full` (CONVENTIONS.md, "Shapes": a text
  # label is never a pill). Removed on purpose (CONVENTIONS.md, "Focus"):
  # `focus-visible:border-ring`, `focus-visible:ring-[3px]`,
  # `focus-visible:ring-ring/50` and the destructive variant's
  # `focus-visible:ring-destructive/*`. `moja_ui.css` draws one outline for every
  # `:focus-visible` element instead.
  @styles [
    base:
      "inline-flex w-fit shrink-0 items-center justify-center gap-1 overflow-hidden rounded-sm " <>
        "border border-transparent px-2 py-0.5 text-xs font-medium whitespace-nowrap " <>
        "transition-[color,box-shadow] " <>
        "aria-invalid:border-destructive aria-invalid:ring-destructive/20 " <>
        "dark:aria-invalid:ring-destructive/40 [&>svg]:pointer-events-none [&>svg]:size-3",
    variants: [
      variant: %{
        "default" => "bg-primary text-primary-foreground [a&]:hover:bg-primary/90",
        "secondary" => "bg-secondary text-secondary-foreground [a&]:hover:bg-secondary/90",
        "destructive" =>
          "bg-destructive text-white dark:bg-destructive/60 [a&]:hover:bg-destructive/90",
        "outline" =>
          "border-border text-foreground [a&]:hover:bg-accent [a&]:hover:text-accent-foreground",
        "ghost" => "[a&]:hover:bg-accent [a&]:hover:text-accent-foreground",
        "link" => "text-primary underline-offset-4 [a&]:hover:underline"
      }
    ],
    defaults: [variant: "default"]
  ]

  @doc """
  The classes of a variant, as one merged string, so another component can wear
  a badge's look.

      badge_variants(variant: "outline")
  """
  @spec badge_variants(keyword() | map()) :: String.t()
  def badge_variants(opts \\ []), do: variants(@styles, opts)

  attr :variant, :string,
    default: "default",
    values: ~w(default secondary destructive outline ghost link)

  attr :navigate, :string, default: nil, doc: "Renders a link that navigates (a new LiveView)."
  attr :patch, :string, default: nil, doc: "Renders a link that patches the current LiveView."
  attr :href, :string, default: nil, doc: "Renders a plain link."
  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(download target rel hreflang referrerpolicy method csrf_token replace),
    doc: "Spread on the `span` or the link: `id`, `title`, `aria-*`, `phx-*`."

  slot :inner_block, required: true

  def badge(assigns) do
    link_attrs =
      for {key, value} <- [navigate: assigns.navigate, patch: assigns.patch, href: assigns.href],
          value != nil,
          do: {key, value}

    assigns =
      assigns
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))
      |> assign(:link_attrs, link_attrs)

    markup(assigns)
  end

  defp markup(%{link_attrs: [_ | _]} = assigns) do
    ~H"""
    <.link {@link_attrs} class={@classes} data-slot="badge" data-variant={@variant} {@rest}>
      {render_slot(@inner_block)}
    </.link>
    """
  end

  defp markup(assigns) do
    ~H"""
    <span class={@classes} data-slot="badge" data-variant={@variant} {@rest}>
      {render_slot(@inner_block)}
    </span>
    """
  end
end
