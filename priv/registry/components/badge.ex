defmodule MojaUI.Components.Badge do
  @moduledoc """
  A small label that tags something: a count, a category, a state word.

  Markup only, no JavaScript. It renders a `<span>`, or a link when `navigate`,
  `patch` or `href` is given, with the same classes. The variants are shadcn/ui
  new-york v4's, with four soft ones for a status. Its corners are `rounded-sm` (6 px at the default `--radius`),
  where shadcn's are fully round, so they follow the corners of your theme.

      <.badge>New</.badge>
      <.badge variant="secondary">Draft</.badge>
      <.badge variant="destructive">Overdue</.badge>
      <.badge variant="outline"><.icon name="circle-check" />Verified</.badge>
      <.badge navigate="/payments?filter=late">Late</.badge>

  `success`, `warning`, `info` and `destructive-soft` are a light tint with a
  coloured icon and text in the colour of the page, so it reads in both themes:

      <.badge variant="success"><.icon name="circle-check" />Paid</.badge>
      <.badge variant="warning">Due soon</.badge>

  `hover="grow"` lets a badge that is a link grow a little under the pointer and with the
  keyboard focus. A badge that is only a label is not pressed, so it raises there.

  They name how a thing stands and not what it is: which of your states is a
  `success` is for you to say. A badge that is a link is focusable and takes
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
        "link" => "text-primary underline-offset-4 [a&]:hover:underline",
        "success" =>
          "border-success/15 bg-success/10 text-foreground [&>svg]:text-success [a&]:hover:bg-success/20",
        "warning" =>
          "border-warning/20 bg-warning/10 text-foreground [&>svg]:text-warning [a&]:hover:bg-warning/20",
        "info" =>
          "border-info/15 bg-info/10 text-foreground [&>svg]:text-info [a&]:hover:bg-info/20",
        "destructive-soft" =>
          "border-destructive/15 bg-destructive/10 text-foreground [&>svg]:text-destructive " <>
            "[a&]:hover:bg-destructive/20"
      },
      # The movement itself is `data-hover` in `moja_ui.css`.
      hover: %{
        "none" => "",
        "grow" => "transition-[color,box-shadow,scale] duration-(--motion-base) ease-enter"
      }
    ],
    defaults: [variant: "default", hover: "none"]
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
    values:
      ~w(default secondary destructive outline ghost link success warning info destructive-soft),
    doc: "`success`, `warning`, `info` and `destructive-soft` are light tints for a status."

  attr :dot, :string,
    default: "none",
    values: ~w(none still pulse),
    doc: "A dot before the text, in the colour of the variant. `pulse` is for something live."

  attr :hover, :string,
    default: "none",
    values: ~w(none grow),
    doc: "`grow`: a badge that is a link grows a little under the pointer."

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

    if link_attrs == [] and assigns.hover != "none" do
      raise ArgumentError, "<.badge hover=…> is for a badge that is a link"
    end

    assigns =
      assigns
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))
      |> assign(:link_attrs, link_attrs)

    markup(assigns)
  end

  defp markup(%{link_attrs: [_ | _]} = assigns) do
    ~H"""
    <.link
      {@link_attrs}
      class={@classes}
      data-slot="badge"
      data-variant={@variant}
      data-hover={@hover != "none" && @hover}
      {@rest}
    >
      <.dot kind={@dot} variant={@variant} />{render_slot(@inner_block)}
    </.link>
    """
  end

  defp markup(assigns) do
    ~H"""
    <span class={@classes} data-slot="badge" data-variant={@variant} {@rest}>
      <.dot kind={@dot} variant={@variant} />{render_slot(@inner_block)}
    </span>
    """
  end

  defp dot(%{kind: "none"} = assigns), do: ~H""

  defp dot(assigns) do
    ~H"""
    <span
      aria-hidden="true"
      data-slot="badge-dot"
      class={["relative me-0.5 size-1.5 shrink-0 rounded-full bg-current", dot_colour(@variant)]}
    >
      <span
        :if={@kind == "pulse"}
        class="absolute inset-0 animate-ping rounded-full bg-current motion-reduce:hidden"
      ></span>
    </span>
    """
  end

  defp dot_colour("success"), do: "text-success"
  defp dot_colour("warning"), do: "text-warning"
  defp dot_colour("info"), do: "text-info"
  defp dot_colour("destructive-soft"), do: "text-destructive"
  defp dot_colour(_variant), do: nil
end
