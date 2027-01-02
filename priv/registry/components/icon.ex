defmodule MojaUI.Components.Icon do
  @moduledoc """
  An inline Lucide icon, or a host icon class.

  Markup only, no JavaScript. Every other component depends on it, so a fresh
  app needs no icon set-up.

  A name in the built-in set draws an inline [Lucide](https://lucide.dev) SVG
  (`lucide-static` 1.94.0, ISC licence): `<.icon name="chevron-down" />`.
  `lucide-<name>` is accepted for a built-in name too, so `lucide-check` and
  `check` draw the same icon. Any other name is put on an empty `span` as a CSS
  class, so a host's own icon classes work: `<.icon name="hero-x-mark" />`.

  The default size is `size-4 shrink-0`. The caller's `class` is merged last, so
  `class="size-6"` replaces the size. Icons are decorative: they carry
  `aria-hidden="true"`. An icon that is the only content of a control makes
  `label` required on that control.

  Add an icon to the built-in set only with the component that needs it.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "icon"

  # The `lucide-static` release the paths below were copied from. Keep it in step
  # with THIRD_PARTY_NOTICES.md and the moduledoc.
  @lucide_version "1.94.0"

  # Every name that has a clause of `svg/1` below.
  @builtin ~w(
    check chevron-down chevron-up chevron-left chevron-right
    chevrons-up-down chevrons-left chevrons-right x circle
    dot minus plus search loader-circle
    ellipsis calendar arrow-left arrow-right arrow-up
    arrow-down arrow-up-down info circle-alert triangle-alert
    circle-check panel-left eye eye-off copy
    grip-vertical external-link circle-x command inbox bell mail slash
    bold italic underline circle-question-mark
    layout-dashboard phone list-checks contact route users bot
    calculator credit-card scroll-text settings log-out
    smile user star
    strikethrough code highlighter link unlink list list-ordered list-todo quote undo-2 redo-2 table text-align-start text-align-center text-align-end heading-1 heading-2 heading-3 pilcrow square-code
    file-text file-spreadsheet image file-audio play pause download rotate-ccw rotate-ccw-square
    flip-horizontal-2 crop upload
    clock hand leaf utensils plane trophy lightbulb hash flag smile-plus
    house folder file send archive trash-2 columns-3 key-round lock
    palette globe life-buoy chart-column package reply sparkles building-2
    shopping-cart terminal file-code square circle-dashed
    thumbs-up thumbs-down pencil paperclip layers flask-conical text-wrap
  )

  attr :name, :string,
    required: true,
    doc:
      "A built-in Lucide name (`check`, `lucide-check`), or any CSS class (`hero-x-mark`) " <>
        "for the host's own icon set."

  attr :class, :any, default: nil, doc: "Merged after `size-4 shrink-0`, so the caller wins."
  attr :rest, :global, doc: "Spread on the `svg` or `span`. `aria-hidden` defaults to `\"true\"`."

  def icon(assigns) do
    name = normalize(assigns.name)
    custom = if name in @builtin, do: nil, else: name

    assigns =
      assigns
      |> assign(:name, name)
      |> assign(:rest, Map.put_new(assigns.rest, :"aria-hidden", "true"))
      |> assign(:classes, cn([custom, "size-4 shrink-0", assigns.class]))

    svg(assigns)
  end

  @doc false
  # The `lucide-static` version the built-in paths were copied from.
  def lucide_version, do: @lucide_version

  defp normalize("lucide-" <> built_in = name),
    do: if(built_in in @builtin, do: built_in, else: name)

  defp normalize(name), do: name

  slot :inner_block, required: true
  attr :class, :string, required: true
  attr :rest, :global

  defp lucide(assigns) do
    ~H"""
    <svg
      xmlns="http://www.w3.org/2000/svg"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      stroke-width="2"
      stroke-linecap="round"
      stroke-linejoin="round"
      class={@class}
      {@rest}
    >
      {render_slot(@inner_block)}
    </svg>
    """
  end

  # Paths copied from lucide-static, one clause per name. Names are literals,
  # never built at run time.
  defp svg(%{name: "check"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M20 6 9 17l-5-5" />
    </.lucide>
    """
  end

  defp svg(%{name: "chevron-down"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m6 9 6 6 6-6" />
    </.lucide>
    """
  end

  defp svg(%{name: "chevron-up"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m18 15-6-6-6 6" />
    </.lucide>
    """
  end

  defp svg(%{name: "chevron-left"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m15 18-6-6 6-6" />
    </.lucide>
    """
  end

  defp svg(%{name: "chevron-right"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m9 18 6-6-6-6" />
    </.lucide>
    """
  end

  defp svg(%{name: "chevrons-up-down"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m7 15 5 5 5-5" />
      <path d="m7 9 5-5 5 5" />
    </.lucide>
    """
  end

  defp svg(%{name: "chevrons-left"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m11 17-5-5 5-5" />
      <path d="m18 17-5-5 5-5" />
    </.lucide>
    """
  end

  defp svg(%{name: "chevrons-right"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m6 17 5-5-5-5" />
      <path d="m13 17 5-5-5-5" />
    </.lucide>
    """
  end

  defp svg(%{name: "x"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M18 6 6 18" />
      <path d="m6 6 12 12" />
    </.lucide>
    """
  end

  defp svg(%{name: "circle"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <circle cx="12" cy="12" r="10" />
    </.lucide>
    """
  end

  defp svg(%{name: "dot"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <circle cx="12" cy="12" r="1" />
    </.lucide>
    """
  end

  defp svg(%{name: "minus"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M5 12h14" />
    </.lucide>
    """
  end

  defp svg(%{name: "plus"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M5 12h14" />
      <path d="M12 5v14" />
    </.lucide>
    """
  end

  defp svg(%{name: "search"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m21 21-4.34-4.34" />
      <circle cx="11" cy="11" r="8" />
    </.lucide>
    """
  end

  defp svg(%{name: "loader-circle"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M21 12a9 9 0 1 1-6.219-8.56" />
    </.lucide>
    """
  end

  defp svg(%{name: "ellipsis"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <circle cx="12" cy="12" r="1" />
      <circle cx="19" cy="12" r="1" />
      <circle cx="5" cy="12" r="1" />
    </.lucide>
    """
  end

  defp svg(%{name: "calendar"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M8 2v3" />
      <path d="M16 2v3" />
      <rect x="3" y="3" width="18" height="18" rx="2" />
      <path d="M3 9h18" />
    </.lucide>
    """
  end

  defp svg(%{name: "arrow-left"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m12 19-7-7 7-7" />
      <path d="M19 12H5" />
    </.lucide>
    """
  end

  defp svg(%{name: "arrow-right"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M5 12h14" />
      <path d="m12 5 7 7-7 7" />
    </.lucide>
    """
  end

  defp svg(%{name: "arrow-up"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m5 12 7-7 7 7" />
      <path d="M12 19V5" />
    </.lucide>
    """
  end

  defp svg(%{name: "arrow-down"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M12 5v14" />
      <path d="m19 12-7 7-7-7" />
    </.lucide>
    """
  end

  defp svg(%{name: "arrow-up-down"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m21 16-4 4-4-4" />
      <path d="M17 20V4" />
      <path d="m3 8 4-4 4 4" />
      <path d="M7 4v16" />
    </.lucide>
    """
  end

  defp svg(%{name: "info"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <circle cx="12" cy="12" r="10" />
      <path d="M12 16v-4" />
      <path d="M12 8h.01" />
    </.lucide>
    """
  end

  defp svg(%{name: "circle-alert"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <circle cx="12" cy="12" r="10" />
      <line x1="12" x2="12" y1="8" y2="12" />
      <line x1="12" x2="12.01" y1="16" y2="16" />
    </.lucide>
    """
  end

  defp svg(%{name: "triangle-alert"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3" />
      <path d="M12 9v4" />
      <path d="M12 17h.01" />
    </.lucide>
    """
  end

  defp svg(%{name: "circle-check"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <circle cx="12" cy="12" r="10" />
      <path d="m16 9-5.5 5.5L8 12" />
    </.lucide>
    """
  end

  defp svg(%{name: "circle-x"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <circle cx="12" cy="12" r="10" />
      <path d="m15 9-6 6" />
      <path d="m9 9 6 6" />
    </.lucide>
    """
  end

  defp svg(%{name: "panel-left"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <rect width="18" height="18" x="3" y="3" rx="2" />
      <path d="M9 3v18" />
    </.lucide>
    """
  end

  defp svg(%{name: "eye"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M2.062 12.348a1 1 0 0 1 0-.696 10.75 10.75 0 0 1 19.876 0 1 1 0 0 1 0 .696 10.75 10.75 0 0 1-19.876 0" />
      <circle cx="12" cy="12" r="3" />
    </.lucide>
    """
  end

  defp svg(%{name: "eye-off"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M10.733 5.076a10.744 10.744 0 0 1 11.205 6.575 1 1 0 0 1 0 .696 10.8 10.8 0 0 1-1.444 2.49" />
      <path d="M14.084 14.158a3 3 0 0 1-4.242-4.242" />
      <path d="M17.479 17.499a10.75 10.75 0 0 1-15.417-5.151 1 1 0 0 1 0-.696 10.75 10.75 0 0 1 4.446-5.143" />
      <path d="m2 2 20 20" />
    </.lucide>
    """
  end

  defp svg(%{name: "copy"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <rect width="14" height="14" x="8" y="8" rx="2" ry="2" />
      <path d="M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2" />
    </.lucide>
    """
  end

  defp svg(%{name: "grip-vertical"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <circle cx="9" cy="12" r="1" />
      <circle cx="9" cy="5" r="1" />
      <circle cx="9" cy="19" r="1" />
      <circle cx="15" cy="12" r="1" />
      <circle cx="15" cy="5" r="1" />
      <circle cx="15" cy="19" r="1" />
    </.lucide>
    """
  end

  defp svg(%{name: "external-link"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M15 3h6v6" />
      <path d="M10 14 21 3" />
      <path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6" />
    </.lucide>
    """
  end

  defp svg(%{name: "command"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M15 6v12a3 3 0 1 0 3-3H6a3 3 0 1 0 3 3V6a3 3 0 1 0-3 3h12a3 3 0 1 0-3-3" />
    </.lucide>
    """
  end

  defp svg(%{name: "inbox"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <polyline points="22 12 16 12 14 15 10 15 8 12 2 12" />
      <path d="M5.45 5.11 2 12v6a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-6l-3.45-6.89A2 2 0 0 0 16.76 4H7.24a2 2 0 0 0-1.79 1.11" />
    </.lucide>
    """
  end

  defp svg(%{name: "bell"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M10.268 21a2 2 0 0 0 3.464 0" />
      <path d="M3.262 15.326A1 1 0 0 0 4 17h16a1 1 0 0 0 .74-1.673C19.41 13.956 18 12.499 18 8A6 6 0 0 0 6 8c0 4.499-1.411 5.956-2.738 7.326" />
    </.lucide>
    """
  end

  defp svg(%{name: "mail"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m22 7-8.991 5.727a2 2 0 0 1-2.009 0L2 7" />
      <rect x="2" y="4" width="20" height="16" rx="2" />
    </.lucide>
    """
  end

  defp svg(%{name: "slash"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M22 2 2 22" />
    </.lucide>
    """
  end

  defp svg(%{name: "bold"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M6 12h9a4 4 0 0 1 0 8H7a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1h7a4 4 0 0 1 0 8" />
    </.lucide>
    """
  end

  defp svg(%{name: "italic"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <line x1="19" x2="10" y1="4" y2="4" />
      <line x1="14" x2="5" y1="20" y2="20" />
      <line x1="15" x2="9" y1="4" y2="20" />
    </.lucide>
    """
  end

  defp svg(%{name: "underline"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M6 4v6a6 6 0 0 0 12 0V4" />
      <line x1="4" x2="20" y1="20" y2="20" />
    </.lucide>
    """
  end

  defp svg(%{name: "circle-question-mark"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <circle cx="12" cy="12" r="10" />
      <path d="M9 9.5a3 2.5 0 0 1 6 0c0 2-2 2-3 3.5" />
      <path d="M12 17h.01" />
    </.lucide>
    """
  end

  defp svg(%{name: "layout-dashboard"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <rect width="7" height="9" x="3" y="3" rx="1" />
      <rect width="7" height="5" x="14" y="3" rx="1" />
      <rect width="7" height="9" x="14" y="12" rx="1" />
      <rect width="7" height="5" x="3" y="16" rx="1" />
    </.lucide>
    """
  end

  defp svg(%{name: "phone"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M13.832 16.568a1 1 0 0 0 1.213-.303l.355-.465A2 2 0 0 1 17 15h3a2 2 0 0 1 2 2v3a2 2 0 0 1-2 2A18 18 0 0 1 2 4a2 2 0 0 1 2-2h3a2 2 0 0 1 2 2v3a2 2 0 0 1-.8 1.6l-.468.351a1 1 0 0 0-.292 1.233 14 14 0 0 0 6.392 6.384" />
    </.lucide>
    """
  end

  defp svg(%{name: "list-checks"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M13 5h8" />
      <path d="M13 12h8" />
      <path d="M13 19h8" />
      <path d="m3 17 2 2 4-4" />
      <path d="m3 7 2 2 4-4" />
    </.lucide>
    """
  end

  defp svg(%{name: "contact"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M16 2v2" />
      <path d="M7 21v-2a2 2 0 0 1 2-2h6a2 2 0 0 1 2 2v2" />
      <path d="M8 2v2" />
      <circle cx="12" cy="10" r="3" />
      <rect x="3" y="3" width="18" height="18" rx="2" />
    </.lucide>
    """
  end

  defp svg(%{name: "route"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M9 5h8.5a1 1 0 0 1 0 7h-11a1 1 0 0 0 0 7H15" />
      <circle cx="18" cy="19" r="3" />
      <circle cx="6" cy="5" r="3" />
    </.lucide>
    """
  end

  defp svg(%{name: "users"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
      <path d="M16 3.128a4 4 0 0 1 0 7.744" />
      <path d="M22 21v-2a4 4 0 0 0-3-3.87" />
      <circle cx="9" cy="7" r="4" />
    </.lucide>
    """
  end

  defp svg(%{name: "bot"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M12 8V4H8" />
      <rect width="16" height="12" x="4" y="8" rx="2" />
      <path d="M2 14h2" />
      <path d="M20 14h2" />
      <path d="M15 13v2" />
      <path d="M9 13v2" />
    </.lucide>
    """
  end

  defp svg(%{name: "calculator"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <rect width="16" height="20" x="4" y="2" rx="2" />
      <line x1="8" x2="16" y1="6" y2="6" />
      <line x1="16" x2="16" y1="14" y2="18" />
      <path d="M16 10h.01" />
      <path d="M12 10h.01" />
      <path d="M8 10h.01" />
      <path d="M12 14h.01" />
      <path d="M8 14h.01" />
      <path d="M12 18h.01" />
      <path d="M8 18h.01" />
    </.lucide>
    """
  end

  defp svg(%{name: "credit-card"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <rect width="20" height="14" x="2" y="5" rx="2" />
      <line x1="2" x2="22" y1="10" y2="10" />
      <path d="M6 14h2" />
    </.lucide>
    """
  end

  defp svg(%{name: "scroll-text"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M15 12h-5" />
      <path d="M15 8h-5" />
      <path d="M19 17V5a2 2 0 0 0-2-2H4" />
      <path d="M8 21h12a2 2 0 0 0 2-2v-1a1 1 0 0 0-1-1H11a1 1 0 0 0-1 1v1a2 2 0 1 1-4 0V5a2 2 0 1 0-4 0v2a1 1 0 0 0 1 1h3" />
    </.lucide>
    """
  end

  defp svg(%{name: "settings"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M9.671 4.136a2.34 2.34 0 0 1 4.659 0 2.34 2.34 0 0 0 3.319 1.915 2.34 2.34 0 0 1 2.33 4.033 2.34 2.34 0 0 0 0 3.831 2.34 2.34 0 0 1-2.33 4.033 2.34 2.34 0 0 0-3.319 1.915 2.34 2.34 0 0 1-4.659 0 2.34 2.34 0 0 0-3.32-1.915 2.34 2.34 0 0 1-2.33-4.033 2.34 2.34 0 0 0 0-3.831A2.34 2.34 0 0 1 6.35 6.051a2.34 2.34 0 0 0 3.319-1.915" />
      <circle cx="12" cy="12" r="3" />
    </.lucide>
    """
  end

  defp svg(%{name: "log-out"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m16 17 5-5-5-5" />
      <path d="M21 12H9" />
      <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
    </.lucide>
    """
  end

  defp svg(%{name: "smile"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M15 10V9" />
      <path d="M16.472 15a6 6 0 0 1-8.943 0" />
      <path d="M9 10V9" />
      <circle cx="12" cy="12" r="10" />
    </.lucide>
    """
  end

  defp svg(%{name: "user"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2" />
      <circle cx="12" cy="7" r="4" />
    </.lucide>
    """
  end

  defp svg(%{name: "heart"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M2 9.5a5.5 5.5 0 0 1 9.591-3.676.56.56 0 0 0 .818 0A5.49 5.49 0 0 1 22 9.5c0 2.29-1.5 4-3 5.5l-5.492 5.313a2 2 0 0 1-3 .019L5 15c-1.5-1.5-3-3.2-3-5.5" />
    </.lucide>
    """
  end

  defp svg(%{name: "star"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M11.525 2.295a.53.53 0 0 1 .95 0l2.31 4.679a2.123 2.123 0 0 0 1.595 1.16l5.166.756a.53.53 0 0 1 .294.904l-3.736 3.638a2.123 2.123 0 0 0-.611 1.878l.882 5.14a.53.53 0 0 1-.771.56l-4.618-2.428a2.122 2.122 0 0 0-1.973 0L6.396 21.01a.53.53 0 0 1-.77-.56l.881-5.139a2.122 2.122 0 0 0-.611-1.879L2.16 9.795a.53.53 0 0 1 .294-.906l5.165-.755a2.122 2.122 0 0 0 1.597-1.16z" />
    </.lucide>
    """
  end

  defp svg(%{name: "file-text"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M6 22a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h8a2.4 2.4 0 0 1 1.704.706l3.588 3.588A2.4 2.4 0 0 1 20 8v12a2 2 0 0 1-2 2z" />
      <path d="M14 2v5a1 1 0 0 0 1 1h5" />
      <path d="M10 9H8" />
      <path d="M16 13H8" />
      <path d="M16 17H8" />
    </.lucide>
    """
  end

  defp svg(%{name: "file-spreadsheet"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M6 22a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h8a2.4 2.4 0 0 1 1.704.706l3.588 3.588A2.4 2.4 0 0 1 20 8v12a2 2 0 0 1-2 2z" />
      <path d="M14 2v5a1 1 0 0 0 1 1h5" />
      <path d="M8 13h2" />
      <path d="M14 13h2" />
      <path d="M8 17h2" />
      <path d="M14 17h2" />
    </.lucide>
    """
  end

  defp svg(%{name: "strikethrough"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M16 4H9a3 3 0 0 0-2.83 4" />
      <path d="M14 12a4 4 0 0 1 0 8H6" />
      <line x1="4" x2="20" y1="12" y2="12" />
    </.lucide>
    """
  end

  defp svg(%{name: "code"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m16 18 6-6-6-6" />
      <path d="m8 6-6 6 6 6" />
    </.lucide>
    """
  end

  defp svg(%{name: "highlighter"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m9 11-6 6v3h9l3-3" />
      <path d="m22 12-4.6 4.6a2 2 0 0 1-2.8 0l-5.2-5.2a2 2 0 0 1 0-2.8L14 4" />
    </.lucide>
    """
  end

  defp svg(%{name: "link"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m11 6 1.5-1.5a5 5 0 0 1 8.415 3.51A5 5 0 0 1 19.5 11.5L18 13" />
      <path d="m13 18-1.5 1.5a5 5 0 0 1-8.415-3.51A5 5 0 0 1 4.5 12.5L6 11" />
      <path d="m9 15 6-6" />
    </.lucide>
    """
  end

  defp svg(%{name: "unlink"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m11 6 1.5-1.5a5 5 0 0 1 8.415 3.51A5 5 0 0 1 19.5 11.5L18 13" />
      <path d="m13 18-1.5 1.5a5 5 0 0 1-8.415-3.51A5 5 0 0 1 4.5 12.5L6 11" />
      <path d="M17 20v2" />
      <path d="M2 7h2" />
      <path d="M20 17h2" />
      <path d="M7 2v2" />
    </.lucide>
    """
  end

  defp svg(%{name: "list"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M3 5h.01" />
      <path d="M3 12h.01" />
      <path d="M3 19h.01" />
      <path d="M8 5h13" />
      <path d="M8 12h13" />
      <path d="M8 19h13" />
    </.lucide>
    """
  end

  defp svg(%{name: "list-ordered"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M11 5h10" />
      <path d="M11 12h10" />
      <path d="M11 19h10" />
      <path d="M4 4h1v5" />
      <path d="M4 9h2" />
      <path d="M6.5 20H3.4c0-1 2.6-1.925 2.6-3.5a1.5 1.5 0 0 0-2.6-1.02" />
    </.lucide>
    """
  end

  defp svg(%{name: "list-todo"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M13 5h8" />
      <path d="M13 12h8" />
      <path d="M13 19h8" />
      <path d="m3 17 2 2 4-4" />
      <rect x="3" y="4" width="6" height="6" rx="1" />
    </.lucide>
    """
  end

  defp svg(%{name: "quote"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M16 3a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2 1 1 0 0 1 1 1v1a2 2 0 0 1-2 2 1 1 0 0 0-1 1v2a1 1 0 0 0 1 1 6 6 0 0 0 6-6V5a2 2 0 0 0-2-2z" />
      <path d="M5 3a2 2 0 0 0-2 2v6a2 2 0 0 0 2 2 1 1 0 0 1 1 1v1a2 2 0 0 1-2 2 1 1 0 0 0-1 1v2a1 1 0 0 0 1 1 6 6 0 0 0 6-6V5a2 2 0 0 0-2-2z" />
    </.lucide>
    """
  end

  defp svg(%{name: "undo-2"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M9 14 4 9l5-5" />
      <path d="M4 9h10.5a5.5 5.5 0 0 1 5.5 5.5 5.5 5.5 0 0 1-5.5 5.5H11" />
    </.lucide>
    """
  end

  defp svg(%{name: "redo-2"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m15 14 5-5-5-5" />
      <path d="M20 9H9.5A5.5 5.5 0 0 0 4 14.5 5.5 5.5 0 0 0 9.5 20H13" />
    </.lucide>
    """
  end

  defp svg(%{name: "table"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M12 3v18" />
      <rect width="18" height="18" x="3" y="3" rx="2" />
      <path d="M3 9h18" />
      <path d="M3 15h18" />
    </.lucide>
    """
  end

  defp svg(%{name: "text-align-start"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M21 5H3" />
      <path d="M15 12H3" />
      <path d="M17 19H3" />
    </.lucide>
    """
  end

  defp svg(%{name: "text-align-center"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M21 5H3" />
      <path d="M17 12H7" />
      <path d="M19 19H5" />
    </.lucide>
    """
  end

  defp svg(%{name: "text-align-end"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M21 5H3" />
      <path d="M21 12H9" />
      <path d="M21 19H7" />
    </.lucide>
    """
  end

  defp svg(%{name: "heading-1"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M4 12h8" />
      <path d="M4 18V6" />
      <path d="M12 18V6" />
      <path d="m17 12 3-2v8" />
    </.lucide>
    """
  end

  defp svg(%{name: "heading-2"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M4 12h8" />
      <path d="M4 18V6" />
      <path d="M12 18V6" />
      <path d="M21 18h-4c0-4 4-3 4-6 0-1.5-2-2.5-4-1" />
    </.lucide>
    """
  end

  defp svg(%{name: "heading-3"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M4 12h8" />
      <path d="M4 18V6" />
      <path d="M12 18V6" />
      <path d="M17.5 10.5c1.7-1 3.5 0 3.5 1.5a2 2 0 0 1-2 2" />
      <path d="M17 17.5c2 1.5 4 .3 4-1.5a2 2 0 0 0-2-2" />
    </.lucide>
    """
  end

  defp svg(%{name: "pilcrow"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M13 4v16" />
      <path d="M17 4v16" />
      <path d="M19 4H9.5a4.5 4.5 0 0 0 0 9H13" />
    </.lucide>
    """
  end

  defp svg(%{name: "square-code"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m10 9-3 3 3 3" />
      <path d="m14 15 3-3-3-3" />
      <rect x="3" y="3" width="18" height="18" rx="2" />
    </.lucide>
    """
  end

  defp svg(%{name: "image"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <rect width="18" height="18" x="3" y="3" rx="2" ry="2" />
      <circle cx="9" cy="9" r="2" />
      <path d="m21 15-3.086-3.086a2 2 0 0 0-2.828 0L6 21" />
    </.lucide>
    """
  end

  defp svg(%{name: "file-audio"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M4 6.835V4a2 2 0 0 1 2-2h8a2.4 2.4 0 0 1 1.706.706l3.588 3.588A2.4 2.4 0 0 1 20 8v12a2 2 0 0 1-2 2h-.343" />
      <path d="M14 2v5a1 1 0 0 0 1 1h5" />
      <path d="M2 19a2 2 0 0 1 4 0v1a2 2 0 0 1-4 0v-4a6 6 0 0 1 12 0v4a2 2 0 0 1-4 0v-1a2 2 0 0 1 4 0" />
    </.lucide>
    """
  end

  defp svg(%{name: "play"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M5 5a2 2 0 0 1 3.008-1.728l11.997 6.998a2 2 0 0 1 .003 3.458l-12 7A2 2 0 0 1 5 19z" />
    </.lucide>
    """
  end

  defp svg(%{name: "pause"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <rect x="14" y="3" width="5" height="18" rx="1" />
      <rect x="5" y="3" width="5" height="18" rx="1" />
    </.lucide>
    """
  end

  defp svg(%{name: "download"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M12 15V3" />
      <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
      <path d="m7 10 5 5 5-5" />
    </.lucide>
    """
  end

  defp svg(%{name: "crop"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M6 2v14a2 2 0 0 0 2 2h14" />
      <path d="M18 22V8a2 2 0 0 0-2-2H2" />
    </.lucide>
    """
  end

  defp svg(%{name: "clock"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <circle cx="12" cy="12" r="10" />
      <path d="M12 6v6l4 2" />
    </.lucide>
    """
  end

  defp svg(%{name: "hand"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M18 11V6a2 2 0 0 0-2-2 2 2 0 0 0-2 2" />
      <path d="M14 10V4a2 2 0 0 0-2-2 2 2 0 0 0-2 2v2" />
      <path d="M10 10.5V6a2 2 0 0 0-2-2 2 2 0 0 0-2 2v8" />
      <path d="M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.86-5.99-2.34l-3.6-3.6a2 2 0 0 1 2.83-2.82L7 15" />
    </.lucide>
    """
  end

  defp svg(%{name: "leaf"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M11 20a10 10 0 0 0 10-10 25.9 25.9 0 0 0-1.04-7.281 1 1 0 0 0-1.755-.325C15.833 5.5 13 5.5 9.8 6.1A7 7 0 0 0 11 20" />
      <path d="M2 21a5 5 0 0 1 2.911-4.544C7.613 15.212 8.351 15.24 11 13" />
    </.lucide>
    """
  end

  defp svg(%{name: "utensils"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2" />
      <path d="M7 2v20" />
      <path d="M21 15V2a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2zm0 0v7" />
    </.lucide>
    """
  end

  defp svg(%{name: "plane"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M17.8 19.2 16 11l3.5-3.5C21 6 21.5 4 21 3c-1-.5-3 0-4.5 1.5L13 8 4.8 6.2c-.5-.1-.9.1-1.1.5l-.3.5c-.2.5-.1 1 .3 1.3L9 12l-2 3H4l-1 1 3 2 2 3 1-1v-3l3-2 3.5 5.3c.3.4.8.5 1.3.3l.5-.2c.4-.3.6-.7.5-1.2" />
    </.lucide>
    """
  end

  defp svg(%{name: "trophy"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M10 14.66V17a1 1 0 0 1-1 1 2 2 0 0 0-2 2v2" />
      <path d="M14 14.66V17a1 1 0 0 0 1 1 2 2 0 0 1 2 2v2" />
      <path d="M17.916 10H19.5A2.5 2.5 0 0 0 22 7.5V5a1 1 0 0 0-1-1h-3" />
      <path d="M4 22h16" />
      <path d="M6 9a6 6 0 0 0 12 0V3a1 1 0 0 0-1-1H7a1 1 0 0 0-1 1z" />
      <path d="M6.084 10H4.5A2.5 2.5 0 0 1 2 7.5V5a1 1 0 0 1 1-1h3" />
    </.lucide>
    """
  end

  defp svg(%{name: "lightbulb"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M15 14c.2-1 .7-1.7 1.5-2.5 1-.9 1.5-2.2 1.5-3.5A6 6 0 0 0 6 8c0 1 .2 2.2 1.5 3.5.7.7 1.3 1.5 1.5 2.5" />
      <path d="M9 18h6" />
      <path d="M10 22h4" />
    </.lucide>
    """
  end

  defp svg(%{name: "hash"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <line x1="4" x2="20" y1="9" y2="9" />
      <line x1="4" x2="20" y1="15" y2="15" />
      <line x1="10" x2="8" y1="3" y2="21" />
      <line x1="16" x2="14" y1="3" y2="21" />
    </.lucide>
    """
  end

  defp svg(%{name: "flag"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M4 22V4a1 1 0 0 1 .4-.8A6 6 0 0 1 8 2c3 0 5 2 7.333 2q2 0 3.067-.8A1 1 0 0 1 20 4v10a1 1 0 0 1-.4.8A6 6 0 0 1 16 16c-3 0-5-2-8-2a6 6 0 0 0-4 1.528" />
    </.lucide>
    """
  end

  defp svg(%{name: "smile-plus"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M13.267 2.08a10 10 0 1 0 8.653 8.653" />
      <path d="M15 10V9" />
      <path d="M16 5h6" />
      <path d="M16.472 15a6 6 0 0 1-8.943 0" />
      <path d="M19 2v6" />
      <path d="M9 10V9" />
    </.lucide>
    """
  end

  defp svg(%{name: "flip-horizontal-2"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m3 7 5 5-5 5V7" />
      <path d="m21 7-5 5 5 5V7" />
      <path d="M12 20v2" />
      <path d="M12 14v2" />
      <path d="M12 8v2" />
      <path d="M12 2v2" />
    </.lucide>
    """
  end

  defp svg(%{name: "rotate-ccw-square"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M20 9V7a2 2 0 0 0-2-2h-6" />
      <path d="m15 2-3 3 3 3" />
      <path d="M20 13v5a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2h2" />
    </.lucide>
    """
  end

  defp svg(%{name: "rotate-ccw"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8" />
      <path d="M3 3v5h5" />
    </.lucide>
    """
  end

  defp svg(%{name: "house"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M15 21v-8a1 1 0 0 0-1-1h-4a1 1 0 0 0-1 1v8" />
      <path d="M3 10a2 2 0 0 1 .709-1.528l7-6a2 2 0 0 1 2.582 0l7 6A2 2 0 0 1 21 10v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
    </.lucide>
    """
  end

  defp svg(%{name: "folder"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M20 20a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.9a2 2 0 0 1-1.69-.9L9.6 3.9A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13a2 2 0 0 0 2 2Z" />
    </.lucide>
    """
  end

  defp svg(%{name: "file"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M6 22a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h8a2.4 2.4 0 0 1 1.704.706l3.588 3.588A2.4 2.4 0 0 1 20 8v12a2 2 0 0 1-2 2z" />
      <path d="M14 2v5a1 1 0 0 0 1 1h5" />
    </.lucide>
    """
  end

  defp svg(%{name: "send"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M10.03 15.76a3 3 0 0 0-1.8-1.8l-5.71-2.08a1 1 0 0 1 .1-1.8l17-7a1 1 0 0 1 1.3 1.3l-7 17a1 1 0 0 1-1.86-.04z" />
      <path d="M20.7 3.3 9.34 14.66" />
    </.lucide>
    """
  end

  defp svg(%{name: "archive"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <rect width="20" height="5" x="2" y="3" rx="1" />
      <path d="M4 8v11a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8" />
      <path d="M10 12h4" />
    </.lucide>
    """
  end

  defp svg(%{name: "trash-2"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M10 11v6" />
      <path d="M14 11v6" />
      <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6" />
      <path d="M3 6h18" />
      <path d="M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2" />
    </.lucide>
    """
  end

  defp svg(%{name: "columns-3"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <rect width="18" height="18" x="3" y="3" rx="2" />
      <path d="M9 3v18" />
      <path d="M15 3v18" />
    </.lucide>
    """
  end

  defp svg(%{name: "key-round"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M2.586 17.414A2 2 0 0 0 2 18.828V21a1 1 0 0 0 1 1h3a1 1 0 0 0 1-1v-1a1 1 0 0 1 1-1h1a1 1 0 0 0 1-1v-1a1 1 0 0 1 1-1h.172a2 2 0 0 0 1.414-.586l.814-.814a6.5 6.5 0 1 0-4-4z" />
      <circle cx="16.5" cy="7.5" r=".5" fill="currentColor" />
    </.lucide>
    """
  end

  defp svg(%{name: "lock"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <rect width="18" height="11" x="3" y="11" rx="2" ry="2" />
      <path d="M7 11V7a5 5 0 0 1 10 0v4" />
    </.lucide>
    """
  end

  defp svg(%{name: "palette"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M12 22a1 1 0 0 1 0-20 10 9 0 0 1 10 9 5 5 0 0 1-5 5h-2.25a1.75 1.75 0 0 0-1.4 2.8l.3.4a1.75 1.75 0 0 1-1.4 2.8z" />
      <circle cx="13.5" cy="6.5" r=".5" fill="currentColor" />
      <circle cx="17.5" cy="10.5" r=".5" fill="currentColor" />
      <circle cx="6.5" cy="12.5" r=".5" fill="currentColor" />
      <circle cx="8.5" cy="7.5" r=".5" fill="currentColor" />
    </.lucide>
    """
  end

  defp svg(%{name: "globe"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <circle cx="12" cy="12" r="10" />
      <path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20" />
      <path d="M2 12h20" />
    </.lucide>
    """
  end

  defp svg(%{name: "life-buoy"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <circle cx="12" cy="12" r="10" />
      <path d="m4.93 4.93 4.24 4.24" />
      <path d="m14.83 9.17 4.24-4.24" />
      <path d="m14.83 14.83 4.24 4.24" />
      <path d="m9.17 14.83-4.24 4.24" />
      <circle cx="12" cy="12" r="4" />
    </.lucide>
    """
  end

  defp svg(%{name: "chart-column"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M3 3v16a2 2 0 0 0 2 2h16" />
      <path d="M18 17V9" />
      <path d="M13 17V5" />
      <path d="M8 17v-3" />
    </.lucide>
    """
  end

  defp svg(%{name: "package"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M11 21.73a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73z" />
      <path d="M12 22V12" />
      <polyline points="3.29 7 12 12 20.71 7" />
      <path d="m7.5 4.27 9 5.15" />
    </.lucide>
    """
  end

  defp svg(%{name: "reply"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M20 18v-2a4 4 0 0 0-4-4H4" />
      <path d="m9 17-5-5 5-5" />
    </.lucide>
    """
  end

  defp svg(%{name: "sparkles"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M11.017 2.814a1 1 0 0 1 1.966 0l1.051 5.558a2 2 0 0 0 1.594 1.594l5.558 1.051a1 1 0 0 1 0 1.966l-5.558 1.051a2 2 0 0 0-1.594 1.594l-1.051 5.558a1 1 0 0 1-1.966 0l-1.051-5.558a2 2 0 0 0-1.594-1.594l-5.558-1.051a1 1 0 0 1 0-1.966l5.558-1.051a2 2 0 0 0 1.594-1.594z" />
      <path d="M20 2v4" />
      <path d="M22 4h-4" />
      <circle cx="4" cy="20" r="2" />
    </.lucide>
    """
  end

  defp svg(%{name: "building-2"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M10 12h4" />
      <path d="M10 8h4" />
      <path d="M14 21v-3a2 2 0 0 0-4 0v3" />
      <path d="M6 10H4a2 2 0 0 0-2 2v7a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-2" />
      <path d="M6 21V5a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v16" />
    </.lucide>
    """
  end

  defp svg(%{name: "shopping-cart"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m2.05 2.05 1.099-.028a1 1 0 0 1 1.008.815l2.69 14.347A1 1 0 0 0 7.83 18H18" />
      <path d="M4.563 5h16.435a1 1 0 0 1 .981 1.204l-1.026 6.226A2 2 0 0 1 18.962 14H6.25" />
      <circle cx="18" cy="20" r="2" />
      <circle cx="8" cy="20" r="2" />
    </.lucide>
    """
  end

  defp svg(%{name: "upload"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M12 3v12" />
      <path d="m17 8-5-5-5 5" />
      <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
    </.lucide>
    """
  end

  defp svg(%{name: "terminal"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M12 19h8" />
      <path d="m4 17 6-6-6-6" />
    </.lucide>
    """
  end

  defp svg(%{name: "file-code"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M6 22a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h8a2.4 2.4 0 0 1 1.704.706l3.588 3.588A2.4 2.4 0 0 1 20 8v12a2 2 0 0 1-2 2z" />
      <path d="M14 2v5a1 1 0 0 0 1 1h5" />
      <path d="M10 12.5 8 15l2 2.5" />
      <path d="m14 12.5 2 2.5-2 2.5" />
    </.lucide>
    """
  end

  defp svg(%{name: "text-wrap"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m16 16-3 3 3 3" />
      <path d="M3 12h14.5a1 1 0 0 1 0 7H13" />
      <path d="M3 19h6" />
      <path d="M3 5h18" />
    </.lucide>
    """
  end

  defp svg(%{name: "square"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <rect width="18" height="18" x="3" y="3" rx="2" />
    </.lucide>
    """
  end

  defp svg(%{name: "circle-dashed"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M10.1 2.182a10 10 0 0 1 3.8 0" />
      <path d="M13.9 21.818a10 10 0 0 1-3.8 0" />
      <path d="M17.609 3.721a10 10 0 0 1 2.69 2.7" />
      <path d="M2.182 13.9a10 10 0 0 1 0-3.8" />
      <path d="M20.279 17.609a10 10 0 0 1-2.7 2.69" />
      <path d="M21.818 10.1a10 10 0 0 1 0 3.8" />
      <path d="M3.721 6.391a10 10 0 0 1 2.7-2.69" />
      <path d="M6.391 20.279a10 10 0 0 1-2.69-2.7" />
    </.lucide>
    """
  end

  defp svg(%{name: "thumbs-up"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M15 5.88 14 10h5.83a2 2 0 0 1 1.92 2.56l-2.33 8A2 2 0 0 1 17.5 22H4a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2h2.76a2 2 0 0 0 1.79-1.11L12 2a3.13 3.13 0 0 1 3 3.88" />
      <path d="M7 10v12" />
    </.lucide>
    """
  end

  defp svg(%{name: "thumbs-down"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M9 18.12 10 14H4.17a2 2 0 0 1-1.92-2.56l2.33-8A2 2 0 0 1 6.5 2H20a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-2.76a2 2 0 0 0-1.79 1.11L12 22a3.13 3.13 0 0 1-3-3.88" />
      <path d="M17 14V2" />
    </.lucide>
    """
  end

  defp svg(%{name: "pencil"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M21.174 6.812a1 1 0 0 0-3.986-3.987L3.842 16.174a2 2 0 0 0-.5.83l-1.321 4.352a.5.5 0 0 0 .623.622l4.353-1.32a2 2 0 0 0 .83-.497z" />
      <path d="m15 5 4 4" />
    </.lucide>
    """
  end

  defp svg(%{name: "paperclip"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="m16 6-8.414 8.586a2 2 0 0 0 2.829 2.829l8.414-8.586a4 4 0 1 0-5.657-5.657l-8.379 8.551a6 6 0 1 0 8.485 8.485l8.379-8.551" />
    </.lucide>
    """
  end

  defp svg(%{name: "layers"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M12.83 2.18a2 2 0 0 0-1.66 0L2.6 6.08a1 1 0 0 0 0 1.83l8.58 3.91a2 2 0 0 0 1.66 0l8.58-3.9a1 1 0 0 0 0-1.83z" />
      <path d="M2 12a1 1 0 0 0 .58.91l8.6 3.91a2 2 0 0 0 1.65 0l8.58-3.9A1 1 0 0 0 22 12" />
      <path d="M2 17a1 1 0 0 0 .58.91l8.6 3.91a2 2 0 0 0 1.65 0l8.58-3.9A1 1 0 0 0 22 17" />
    </.lucide>
    """
  end

  defp svg(%{name: "flask-conical"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M14 2v6a2 2 0 0 0 .245.96l5.51 10.08A2 2 0 0 1 18 22H6a2 2 0 0 1-1.755-2.96l5.51-10.08A2 2 0 0 0 10 8V2" />
      <path d="M6.453 15h11.094" />
      <path d="M8.5 2h7" />
    </.lucide>
    """
  end

  # Anything else: a host icon class, such as `hero-x-mark`.
  defp svg(assigns) do
    ~H"""
    <span class={@classes} {@rest} />
    """
  end
end
