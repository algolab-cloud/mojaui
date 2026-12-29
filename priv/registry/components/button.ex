defmodule MojaUI.Components.Button do
  @moduledoc """
  A button, or a link that looks like one.

  Markup only, no JavaScript. It renders a `<button>`, or a link when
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

  For work the server does, `state` lets the button report back. The label changes
  in place, from yours to "Loading", then "Done" or "Failed", and the button keeps
  the width of its longest label. The server sets the state, and sets it back to
  `idle` when the answer has been read:

      <.button state={@save} loading_label="Saving" phx-click="save">Save changes</.button>

  A press makes the button a little smaller while it is held. `--motion: 0` in the
  theme, or a person's own setting for less motion, turns both movements off.

  `hover="nudge"` moves the last icon a little along the line while the pointer or the
  keyboard focus is on the button, for an arrow that leads on. `nudge-back` moves the
  first one back. Both turn round in right-to-left text:

      <.button hover="nudge">Next<.icon name="arrow-right" class="rtl:-scale-x-100" /></.button>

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
  # cannot be `disabled`. Added too: a press makes the button a little smaller
  # (`--press`). The theme sets `--press` to 1 for one that opens a popup, which
  # is placed beside the button, and for those joined in a `button_group`.
  @styles [
    base:
      "inline-flex shrink-0 items-center justify-center gap-2 rounded-md text-sm font-medium " <>
        "whitespace-nowrap transition-all " <>
        "disabled:pointer-events-none disabled:opacity-50 " <>
        "aria-disabled:pointer-events-none aria-disabled:opacity-50 " <>
        "aria-invalid:border-destructive aria-invalid:ring-destructive/20 " <>
        "dark:aria-invalid:ring-destructive/40 " <>
        "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4 " <>
        "active:scale-(--press)",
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
        "link" => "text-primary underline-offset-4 [--press:1] hover:underline"
      },
      size: %{
        "default" => "h-9 px-4 py-2 has-[>svg]:px-3",
        "xs" =>
          "h-6 gap-1 rounded-sm px-2 text-xs has-[>svg]:px-1.5 [&_svg:not([class*='size-'])]:size-3",
        "sm" => "h-8 gap-1.5 rounded-md px-3 has-[>svg]:px-2.5",
        "lg" => "h-10 rounded-md px-6 has-[>svg]:px-4",
        "icon" => "size-9",
        "icon-xs" => "size-6 rounded-sm [&_svg:not([class*='size-'])]:size-3",
        "icon-sm" => "size-8",
        "icon-lg" => "size-10"
      },
      # The movement itself is `data-hover` in `moja_ui.css`.
      hover: %{"none" => "", "nudge" => "", "nudge-back" => ""}
    ],
    defaults: [variant: "default", size: @default_size, hover: "none"]
  ]

  @states ~w(idle loading success error)

  # The label that shows takes its place while the one before leaves upwards. No
  # blur: WebKit without a graphics card drew it at a few frames a second.
  @state_label "invisible col-start-1 row-start-1 inline-flex items-center gap-2 opacity-0 scale-90 " <>
                 "transition-[opacity,translate,scale,visibility] duration-(--motion-base) ease-enter " <>
                 "data-shown:visible data-shown:translate-y-0 data-shown:opacity-100 " <>
                 "data-shown:scale-100"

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

  attr :hover, :string,
    default: "none",
    values: ~w(none nudge nudge-back),
    doc: "Under the pointer the last icon moves a little on, or the first one a little back."

  attr :navigate, :string, default: nil, doc: "Renders a link that navigates (a new LiveView)."
  attr :patch, :string, default: nil, doc: "Renders a link that patches the current LiveView."
  attr :href, :string, default: nil, doc: "Renders a plain link."

  attr :loading, :boolean,
    default: false,
    doc:
      "Disables the button, sets `aria-busy` and shows a spinner and a hidden " <>
        "\"Loading\" before the content."

  attr :state, :string,
    default: nil,
    values: [nil | ~w(idle loading success error)],
    doc:
      "For a button that reports back: the label changes in place, and the width stays that " <>
        "of the longest one. `loading` also disables the button. The server owns it."

  attr :loading_label, :string,
    default: nil,
    doc: "Shown in the state `loading`. Defaults to \"Loading\"."

  attr :success_label, :string,
    default: nil,
    doc: "Shown in the state `success`. Defaults to \"Done\"."

  attr :error_label, :string,
    default: nil,
    doc: "Shown in the state `error`. Defaults to \"Failed\"."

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

    loading = assigns.loading || assigns.state == "loading"
    inactive = assigns.disabled || loading

    link_attrs =
      for {key, value} <- [navigate: assigns.navigate, patch: assigns.patch, href: assigns.href],
          value != nil,
          do: {key, value}

    require_state!(assigns, link_attrs)

    assigns =
      assigns
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))
      |> assign(:inactive, inactive)
      |> assign(:hover, assigns.hover != "none" && assigns.hover)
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
      data-hover={@hover}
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
      data-hover={@hover}
      {@rest}
    >
      {render_slot(@inner_block)}
    </.link>
    """
  end

  # Every label is there from the start, in one grid cell, so the button is as wide
  # as its longest one. A patch changes `data-state` and `data-shown`, no more.
  defp markup(%{state: state} = assigns) when is_binary(state) do
    at = Enum.find_index(@states, &(&1 == state))

    assigns =
      assign(assigns,
        at: at,
        base: @state_label,
        labels: [
          {nil, nil},
          {"loader-circle", assigns.loading_label || dgettext("moja_ui", "Loading")},
          {"check", assigns.success_label || dgettext("moja_ui", "Done")},
          {"x", assigns.error_label || dgettext("moja_ui", "Failed")}
        ]
      )

    ~H"""
    <button
      type={@type}
      disabled={@inactive}
      aria-busy={@state == "loading" && "true"}
      aria-label={@label}
      class={@classes}
      data-slot="button"
      data-variant={@variant}
      data-size={@size}
      data-hover={@hover}
      data-state={@state}
      {@rest}
    >
      <span aria-live="polite" class="inline-grid place-items-center">
        <span
          :for={{{icon, text}, i} <- Enum.with_index(@labels)}
          data-slot="button-state"
          data-shown={i == @at}
          class={[@base, if(i < @at, do: "-translate-y-3", else: "translate-y-3")]}
        >
          <.icon
            :if={icon}
            name={icon}
            class={[
              @spinner_class,
              icon == "loader-circle" && "animate-spin motion-reduce:animate-none"
            ]}
          />{if icon, do: text, else: render_slot(@inner_block)}
        </span>
      </span>
    </button>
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
      data-hover={@hover}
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

  defp require_state!(%{state: nil}, _links), do: :ok

  defp require_state!(%{state: state}, _links) when state not in @states do
    raise ArgumentError,
          "<.button state=#{inspect(state)}> must be one of #{Enum.join(@states, ", ")}."
  end

  defp require_state!(_assigns, [_ | _]) do
    raise ArgumentError, "<.button state=…> is for a button; a link leaves the page."
  end

  defp require_state!(%{size: size}, _links) when size in @icon_sizes do
    raise ArgumentError, "<.button state=…> shows words, so it cannot have an icon size."
  end

  defp require_state!(_assigns, _links), do: :ok

  defp require_label!(%{size: size, label: label}) when size in @icon_sizes do
    if label in [nil, ""] do
      raise ArgumentError,
            "<.button size=#{inspect(size)}> has no visible text, so it needs a `label` " <>
              "(its accessible name). Add label={dgettext(\"moja_ui\", \"…\")}."
    end
  end

  defp require_label!(_assigns), do: :ok
end
