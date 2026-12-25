defmodule MojaUI.Components.Marker do
  @moduledoc """
  A separator inside a chat: "Today", "Unread", "Searching…", a status line.

  Markup only, no JavaScript. The look is shadcn/ui new-york v4's `marker` and
  its parts:

      <.marker variant="separator"><.marker_content>Today</.marker_content></.marker>
      <.marker><.marker_icon><.icon name="loader-circle" /></.marker_icon><.marker_content>Searching…</.marker_content></.marker>

  `variant` is `default` (a row of muted text with an optional icon),
  `separator` (the content centred between two hairlines) and `border` (a
  bottom hairline under the whole row).

  `shimmer` on `marker_content` lets a calm shine pass over the text while
  something is being worked on. It is only looks: say what happens in words and
  put `role="status"` on the marker, so a screen reader hears it too. With
  reduced motion the text stands still in its usual colour. The movement is the
  `moja-shimmer` keyframes of `moja_ui.css`; in an app with an older copy of that
  file the text just stands still.

      <.marker role="status"><.marker_content shimmer>Working…</.marker_content></.marker>

  With `navigate`, `patch` or `href` the marker renders a link — an "all
  reactions" or "expand" marker, for instance — and with `type` a button.
  Links inside `marker_content` are underlined.

  ## Keyboard

  Pattern: none

  No keys of its own. A marker that is a link or a button is reached with
  `Tab` and activated with `Enter` or `Space`, like any link or button.
  """
  use MojaUI.Component

  @moja_ui_name "marker"

  # The class strings of the shadcn/ui new-york v4 `marker` registry item
  # (MIT; THIRD_PARTY_NOTICES.md). `text-left`, `before:mr-1` and `after:ml-1`
  # are written with logical utilities (CONVENTIONS.md, "Logical direction").
  @styles [
    base:
      "group/marker relative flex min-h-4 w-full items-center gap-2 text-start text-sm " <>
        "text-muted-foreground [&_svg:not([class*='size-'])]:size-4 [a]:underline " <>
        "[a]:underline-offset-3 [a]:hover:text-foreground",
    variants: [
      variant: %{
        "default" => "",
        "separator" =>
          "before:me-1 before:h-px before:min-w-0 before:flex-1 before:bg-border " <>
            "after:ms-1 after:h-px after:min-w-0 after:flex-1 after:bg-border",
        "border" => "border-b border-border pb-2"
      }
    ],
    defaults: [variant: "default"]
  ]

  # The text is cut out of a gradient wider than itself: the usual
  # colour everywhere, with one band of the full text colour in the middle. At
  # both ends of the movement that band is out of sight.
  @shine "animate-shimmer bg-[linear-gradient(100deg,var(--muted-foreground)_42%,var(--foreground)_50%,var(--muted-foreground)_58%)] " <>
           "bg-[length:250%_100%] bg-clip-text text-transparent " <>
           "rtl:[animation-direction:reverse] motion-reduce:animate-none " <>
           "motion-reduce:bg-none motion-reduce:text-muted-foreground"

  attr :id, :string, default: nil

  attr :variant, :string,
    default: "default",
    values: ~w(default separator border)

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
    doc: "`marker_icon` and `marker_content`, or any content."

  @doc "The marker row."
  def marker(assigns) do
    link_attrs =
      for {key, value} <- [navigate: assigns.navigate, patch: assigns.patch, href: assigns.href],
          value != nil,
          do: {key, value}

    if assigns.type != nil and assigns.type not in ~w(button submit reset) do
      raise ArgumentError,
            "marker :type must be one of \"button\", \"submit\", \"reset\"; " <>
              "got: #{inspect(assigns.type)}"
    end

    assigns =
      assigns
      |> assign(:link_attrs, link_attrs)
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))

    markup(assigns)
  end

  defp markup(%{link_attrs: [_ | _]} = assigns) do
    ~H"""
    <.link
      {@link_attrs}
      id={@id}
      data-slot="marker"
      data-variant={@variant}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </.link>
    """
  end

  defp markup(%{type: type} = assigns) when is_binary(type) do
    ~H"""
    <button
      type={@type}
      id={@id}
      data-slot="marker"
      data-variant={@variant}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </button>
    """
  end

  defp markup(assigns) do
    ~H"""
    <div id={@id} data-slot="marker" data-variant={@variant} class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "An `icon`."

  @doc """
  The small icon at the start of a marker. Decorative: `aria-hidden`.
  """
  def marker_icon(assigns) do
    ~H"""
    <span
      data-slot="marker-icon"
      aria-hidden="true"
      class={cn(["size-4 shrink-0 [&_svg:not([class*='size-'])]:size-4", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </span>
    """
  end

  attr :shimmer, :boolean,
    default: false,
    doc: "A calm shine moves over the text, for work in progress. Off with reduced motion."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "The marker text."

  @doc "The marker's text."
  def marker_content(assigns) do
    assigns = assign(assigns, :shine, @shine)

    ~H"""
    <span
      data-slot="marker-content"
      class={
        cn([
          "min-w-0 wrap-break-word group-data-[variant=separator]/marker:flex-none " <>
            "group-data-[variant=separator]/marker:text-center " <>
            "*:[a]:underline *:[a]:underline-offset-3 *:[a]:hover:text-foreground",
          @shimmer && @shine,
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </span>
    """
  end
end
