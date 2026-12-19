defmodule MojaUI.Components.Icon do
  @moduledoc """
  An inline Lucide icon, or a host icon class.

  Class A: markup only, no JavaScript. Every other component depends on it, so a
  fresh app needs no icon set-up.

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
    calculator credit-card settings smile user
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

  defp svg(%{name: "settings"} = assigns) do
    ~H"""
    <.lucide class={@classes} {@rest}>
      <path d="M9.671 4.136a2.34 2.34 0 0 1 4.659 0 2.34 2.34 0 0 0 3.319 1.915 2.34 2.34 0 0 1 2.33 4.033 2.34 2.34 0 0 0 0 3.831 2.34 2.34 0 0 1-2.33 4.033 2.34 2.34 0 0 0-3.319 1.915 2.34 2.34 0 0 1-4.659 0 2.34 2.34 0 0 0-3.32-1.915 2.34 2.34 0 0 1-2.33-4.033 2.34 2.34 0 0 0 0-3.831A2.34 2.34 0 0 1 6.35 6.051a2.34 2.34 0 0 0 3.319-1.915" />
      <circle cx="12" cy="12" r="3" />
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

  # Anything else: a host icon class, such as `hero-x-mark`.
  defp svg(assigns) do
    ~H"""
    <span class={@classes} {@rest} />
    """
  end
end
