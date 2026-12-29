defmodule MojaUI.Components.Spinner do
  @moduledoc """
  A small moving sign that says something is loading: a ring, dots, bars or a grid.

  Markup only, no JavaScript. It is the Lucide `loader-circle` icon with
  `animate-spin`, and it is a live region: `role="status"` with an accessible
  name, so a screen reader announces "Loading" (in Kiswahili, "Inapakia") when
  it appears.

      <.spinner />
      <.spinner size="lg" />
      <.spinner label="Saving" />
      <.spinner class="text-muted-foreground" />

  `label` is the spoken name and defaults to the translated word for "Loading".
  Say what is loading where you can ("Saving", "Searching").

  The sizes are `sm` (`size-3`), `default` (`size-4`), `lg` (`size-6`) and `xl`
  (`size-8`). The ring takes the colour of the text around it. Under
  `prefers-reduced-motion` the ring stops turning; it stays on screen, and the
  status role still tells assistive technology what is going on.

  `variant` picks another sign: `dots`, `bars` or `grid`, whose parts fade one after
  the other. They are drawn in the same square as the ring, so any `size` and any
  place that takes the ring takes them. They too stand still under reduced motion.

      <.spinner variant="dots" size="lg" />

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "spinner"

  @styles [
    base: "",
    variants: [
      variant: %{
        "ring" => "animate-spin motion-reduce:animate-none",
        "dots" => "shrink-0",
        "bars" => "shrink-0",
        "grid" => "shrink-0"
      },
      size: %{"sm" => "size-3", "default" => "size-4", "lg" => "size-6", "xl" => "size-8"}
    ],
    defaults: [size: "default", variant: "ring"]
  ]

  # One part of `dots`, `bars` and `grid`. Literal delays, so Tailwind's scanner sees each one.
  @part "animate-beat origin-center [transform-box:fill-box] motion-reduce:animate-none"
  @delays ~w([animation-delay:-1.05s] [animation-delay:-0.9s] [animation-delay:-0.75s]
             [animation-delay:-0.6s] [animation-delay:-0.45s])

  attr :variant, :string,
    default: "ring",
    values: ~w(ring dots bars grid),
    doc: "The sign: a turning `ring`, or `dots`, `bars` or a `grid` that fade in turn."

  attr :size, :string, default: "default", values: ~w(sm default lg xl)

  attr :label, :string,
    default: nil,
    doc: "The spoken name. Defaults to the translated word for \"Loading\"."

  attr :class, :any, default: nil
  attr :rest, :global

  def spinner(assigns) do
    assigns = assign(assigns, :classes, cn([variants(@styles, assigns), assigns.class]))

    draw(assigns)
  end

  defp draw(%{variant: "ring"} = assigns) do
    ~H"""
    <.icon
      name="loader-circle"
      role="status"
      aria-label={@label || dgettext("moja_ui", "Loading")}
      aria-hidden={nil}
      data-slot="spinner"
      class={@classes}
      {@rest}
    />
    """
  end

  defp draw(assigns) do
    assigns = assign(assigns, :parts, parts(assigns.variant))

    ~H"""
    <svg
      viewBox="0 0 24 24"
      fill="currentColor"
      role="status"
      aria-label={@label || dgettext("moja_ui", "Loading")}
      data-slot="spinner"
      data-variant={@variant}
      class={@classes}
      {@rest}
    >
      <rect :for={{part, class} <- @parts} {part} class={class} />
    </svg>
    """
  end

  defp parts("dots"),
    do: for({x, i} <- Enum.with_index([1, 9, 17]), do: {box(x, 9, 6, 6, 3), beat(i)})

  defp parts("bars"),
    do: for({x, i} <- Enum.with_index([2, 10, 18]), do: {box(x, 4, 4, 16, 1.5), beat(i)})

  # The squares fade along the diagonal.
  defp parts("grid"),
    do:
      for(
        {y, row} <- Enum.with_index([2, 9, 16]),
        {x, col} <- Enum.with_index([2, 9, 16]),
        do: {box(x, y, 6, 6, 1), beat(row + col)}
      )

  defp box(x, y, width, height, radius),
    do: %{x: x, y: y, width: width, height: height, rx: radius}

  defp beat(index), do: [@part, Enum.at(@delays, index)]
end
