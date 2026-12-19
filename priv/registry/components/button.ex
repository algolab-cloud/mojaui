defmodule MojaUI.Components.Button do
  @moduledoc """
  A button, or a link that looks like one.

  Class A: markup only, no JavaScript. It renders a `<button>`, or a link when
  `navigate`, `patch` or `href` is given, with the same classes. Variants and
  sizes are shadcn/ui new-york v4's.

      <.button>Save</.button>
      <.button variant="outline" size="sm" phx-click="refresh">Refresh</.button>
      <.button variant="destructive" loading={@deleting}>Delete</.button>
      <.button navigate="/payments">View payments</.button>
      <.button size="icon" label="Close"><.icon name="x" /></.button>

  A disabled link has no `href` and carries `aria-disabled="true"`, because a
  link has no `disabled` state of its own. `loading` disables the button, sets
  `aria-busy="true"` and puts a spinner and the word "Loading" (for screen
  readers) before the content.

  An icon size (`icon`, `icon-xs`, `icon-sm`, `icon-lg`) has no visible text, so
  `label` is required there: it becomes the `aria-label`. Rendering without it
  raises an `ArgumentError`.

  `button_variants/1` returns the same classes as a string, so another component
  (a pagination link, a dialog action) can borrow them.

  ## Keyboard

  Pattern: Button

  | Key | Action |
  |---|---|
  | `Enter` | Activates the button, or follows the link |
  | `Space` | Activates the button (a link is not activated by it) |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "button"
  @default_size MojaUI.default(:size, "default")

  @variants ~w(default destructive outline secondary ghost link)
  @sizes ~w(default xs sm lg icon icon-xs icon-sm icon-lg)
  @icon_sizes ~w(icon icon-xs icon-sm icon-lg)
  @small_sizes ~w(xs icon-xs)

  # The class strings of the shadcn/ui new-york v4 `button` registry item, in
  # order. Removed on purpose (CONVENTIONS.md, "Focus"): `outline-none`,
  # `focus-visible:border-ring`, `focus-visible:ring-[3px]`,
  # `focus-visible:ring-ring/50` and the destructive variant's
  # `focus-visible:ring-destructive/*`. `moja_ui.css` draws one outline for every
  # `:focus-visible` element instead. Added: `aria-disabled:*`, because a link
  # cannot be `disabled`.
  @styles [
    base:
      "inline-flex shrink-0 items-center justify-center gap-2 rounded-md text-sm font-medium " <>
        "whitespace-nowrap transition-all " <>
        "disabled:pointer-events-none disabled:opacity-50 " <>
        "aria-disabled:pointer-events-none aria-disabled:opacity-50 " <>
        "aria-invalid:border-destructive aria-invalid:ring-destructive/20 " <>
        "dark:aria-invalid:ring-destructive/40 " <>
        "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
    variants: [
      variant: %{
        "default" => "bg-primary text-primary-foreground hover:bg-primary/90",
        "destructive" =>
          "bg-destructive text-white hover:bg-destructive/90 dark:bg-destructive/60",
        "outline" =>
          "border bg-background shadow-xs hover:bg-accent hover:text-accent-foreground " <>
            "dark:border-input dark:bg-input/30 dark:hover:bg-input/50",
        "secondary" => "bg-secondary text-secondary-foreground hover:bg-secondary/80",
        "ghost" => "hover:bg-accent hover:text-accent-foreground dark:hover:bg-accent/50",
        "link" => "text-primary underline-offset-4 hover:underline"
      },
      size: %{
        "default" => "h-9 px-4 py-2 has-[>svg]:px-3",
        "xs" =>
          "h-6 gap-1 rounded-md px-2 text-xs has-[>svg]:px-1.5 [&_svg:not([class*='size-'])]:size-3",
        "sm" => "h-8 gap-1.5 rounded-md px-3 has-[>svg]:px-2.5",
        "lg" => "h-10 rounded-md px-6 has-[>svg]:px-4",
        "icon" => "size-9",
        "icon-xs" => "size-6 rounded-md [&_svg:not([class*='size-'])]:size-3",
        "icon-sm" => "size-8",
        "icon-lg" => "size-10"
      }
    ],
    defaults: [variant: "default", size: @default_size]
  ]

  @doc """
  The classes of a variant and size, as one merged string.

      button_variants(variant: "outline", size: "sm")

  `nil` or a missing key takes the default. An unknown value raises
  `ArgumentError`.
  """
  @spec button_variants(keyword() | map()) :: String.t()
  def button_variants(opts \\ []), do: variants(@styles, opts)

  attr :type, :string,
    default: "button",
    values: ~w(button submit reset),
    doc: "The `type` of the `<button>`. Ignored when the button renders a link."

  attr :variant, :string, default: "default", values: @variants

  attr :size, :string,
    default: @default_size,
    values: @sizes,
    doc: "`icon`, `icon-xs`, `icon-sm` and `icon-lg` are squares and need `label`."

  attr :navigate, :string, default: nil, doc: "Renders a link that navigates (a new LiveView)."
  attr :patch, :string, default: nil, doc: "Renders a link that patches the current LiveView."
  attr :href, :string, default: nil, doc: "Renders a plain link."

  attr :loading, :boolean,
    default: false,
    doc:
      "Disables the button, sets `aria-busy` and shows a spinner and a hidden " <>
        "\"Loading\" before the content."

  attr :disabled, :boolean,
    default: false,
    doc: "A link has no `href` and `aria-disabled=\"true\"` while disabled."

  attr :label, :string,
    default: nil,
    doc: "The accessible name (`aria-label`). Required for the icon sizes."

  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(form name value formaction formenctype formmethod formnovalidate formtarget
         download target rel hreflang referrerpolicy method csrf_token replace),
    doc: "Spread on the `button` or the link: `phx-click`, `form`, `name`, `value`, `aria-*`."

  slot :inner_block, required: true

  def button(assigns) do
    require_label!(assigns)

    inactive = assigns.disabled || assigns.loading

    link_attrs =
      for {key, value} <- [navigate: assigns.navigate, patch: assigns.patch, href: assigns.href],
          value != nil,
          do: {key, value}

    assigns =
      assigns
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))
      |> assign(:inactive, inactive)
      |> assign(:link_attrs, link_attrs)
      |> assign(:spinner_class, if(assigns.size in @small_sizes, do: "size-3", else: "size-4"))

    markup(assigns)
  end

  # A link that cannot be followed: no `href`, so it is not a link to the browser,
  # and `role="link"` plus `aria-disabled` tell assistive technology what it is.
  defp markup(%{link_attrs: [_ | _], inactive: true} = assigns) do
    ~H"""
    <a
      role="link"
      aria-disabled="true"
      aria-busy={@loading && "true"}
      aria-label={@label}
      class={@classes}
      data-slot="button"
      data-variant={@variant}
      data-size={@size}
      {@rest}
    >
      <.spinner :if={@loading} class={@spinner_class} />{render_slot(@inner_block)}
    </a>
    """
  end

  defp markup(%{link_attrs: [_ | _]} = assigns) do
    ~H"""
    <.link
      {@link_attrs}
      aria-label={@label}
      class={@classes}
      data-slot="button"
      data-variant={@variant}
      data-size={@size}
      {@rest}
    >
      {render_slot(@inner_block)}
    </.link>
    """
  end

  defp markup(assigns) do
    ~H"""
    <button
      type={@type}
      disabled={@inactive}
      aria-busy={@loading && "true"}
      aria-label={@label}
      class={@classes}
      data-slot="button"
      data-variant={@variant}
      data-size={@size}
      {@rest}
    >
      <.spinner :if={@loading} class={@spinner_class} />{render_slot(@inner_block)}
    </button>
    """
  end

  attr :class, :string, required: true

  defp spinner(assigns) do
    ~H"""
    <.icon name="loader-circle" class={["animate-spin motion-reduce:animate-none", @class]} />
    <span class="sr-only">{dgettext("moja_ui", "Loading")}</span>
    """
  end

  defp require_label!(%{size: size, label: label}) when size in @icon_sizes do
    if label in [nil, ""] do
      raise ArgumentError,
            "<.button size=#{inspect(size)}> has no visible text, so it needs a `label` " <>
              "(its accessible name). Add label={dgettext(\"moja_ui\", \"…\")}."
    end
  end

  defp require_label!(_assigns), do: :ok
end
