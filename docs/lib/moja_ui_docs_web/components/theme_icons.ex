defmodule MojaUIDocsWeb.ThemeIcons do
  @moduledoc """
  The Lucide icons (ISC, version 1.94.0) that only the theme builder draws. The registry's
  `icon` holds the icons components need, so these stay with the page.
  """
  use Phoenix.Component

  attr :name, :string, required: true
  attr :class, :any, default: "size-4"

  @doc "One icon, hidden from screen readers."
  def glyph(assigns) do
    ~H"""
    <svg
      xmlns="http://www.w3.org/2000/svg"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      stroke-width="2"
      stroke-linecap="round"
      stroke-linejoin="round"
      aria-hidden="true"
      class={["shrink-0", @class]}
    >
      {Phoenix.HTML.raw(paths(@name))}
    </svg>
    """
  end

  defp paths("lock"),
    do:
      ~S|<rect width="18" height="11" x="3" y="11" rx="2" ry="2"/>| <>
        ~S|<path d="M7 11V7a5 5 0 0 1 10 0v4"/>|

  defp paths("lock-open"),
    do:
      ~S|<rect width="18" height="11" x="3" y="11" rx="2" ry="2"/>| <>
        ~S|<path d="M7 11V7a5 5 0 0 1 9.9-1"/>|

  defp paths("shuffle"),
    do:
      ~S|<path d="m18 14 4 4-4 4"/>| <>
        ~S|<path d="m18 2 4 4-4 4"/>| <>
        ~S|<path d="M2 18h1.973a4 4 0 0 0 3.3-1.7l5.454-8.6a4 4 0 0 1 3.3-1.7H22"/>| <>
        ~S|<path d="M2 6h1.972a4 4 0 0 1 3.6 2.2"/>| <>
        ~S|<path d="M22 18h-6.041a4 4 0 0 1-3.3-1.8l-.359-.45"/>|

  defp paths("undo-2"),
    do:
      ~S|<path d="M9 14 4 9l5-5"/>| <>
        ~S|<path d="M4 9h10.5a5.5 5.5 0 0 1 5.5 5.5 5.5 5.5 0 0 1-5.5 5.5H11"/>|

  defp paths("redo-2"),
    do:
      ~S|<path d="m15 14 5-5-5-5"/>| <>
        ~S|<path d="M20 9H9.5A5.5 5.5 0 0 0 4 14.5 5.5 5.5 0 0 0 9.5 20H13"/>|

  defp paths("rotate-ccw"),
    do:
      ~S|<path d="M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8"/>| <>
        ~S|<path d="M3 3v5h5"/>|

  defp paths("palette"),
    do:
      ~S|<path d="M12 22a1 1 0 0 1 0-20 10 9 0 0 1 10 9 5 5 0 0 1-5 5h-2.25a1.75 1.75 0 0 0-1.4 2.8l.3.4a1.75 1.75 0 0 1-1.4 2.8z"/>| <>
        ~S|<circle cx="13.5" cy="6.5" r=".5" fill="currentColor"/>| <>
        ~S|<circle cx="17.5" cy="10.5" r=".5" fill="currentColor"/>| <>
        ~S|<circle cx="6.5" cy="12.5" r=".5" fill="currentColor"/>| <>
        ~S|<circle cx="8.5" cy="7.5" r=".5" fill="currentColor"/>|

  defp paths("sun"),
    do:
      ~S|<circle cx="12" cy="12" r="4"/>| <>
        ~S|<path d="M12 2v2"/>| <>
        ~S|<path d="M12 20v2"/>| <>
        ~S|<path d="m4.93 4.93 1.41 1.41"/>| <>
        ~S|<path d="m17.66 17.66 1.41 1.41"/>| <>
        ~S|<path d="M2 12h2"/>| <>
        ~S|<path d="M20 12h2"/>| <>
        ~S|<path d="m6.34 17.66-1.41 1.41"/>| <>
        ~S|<path d="m19.07 4.93-1.41 1.41"/>|

  defp paths("moon"),
    do:
      ~S|<path d="M20.985 12.486a9 9 0 1 1-9.473-9.472c.405-.022.617.46.402.803a6 6 0 0 0 8.268 8.268c.344-.215.825-.004.803.401"/>|

  defp paths("columns-2"),
    do:
      ~S|<rect width="18" height="18" x="3" y="3" rx="2"/>| <>
        ~S|<path d="M12 3v18"/>|

  defp paths("external-link"),
    do:
      ~S|<path d="M15 3h6v6"/>| <>
        ~S|<path d="M10 14 21 3"/>| <>
        ~S|<path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/>|

  defp paths("sliders-horizontal"),
    do:
      ~S|<path d="M10 5H3"/>| <>
        ~S|<path d="M12 19H3"/>| <>
        ~S|<path d="M14 3v4"/>| <>
        ~S|<path d="M16 17v4"/>| <>
        ~S|<path d="M21 12h-9"/>| <>
        ~S|<path d="M21 19h-5"/>| <>
        ~S|<path d="M21 5h-7"/>| <>
        ~S|<path d="M8 10v4"/>| <>
        ~S|<path d="M8 12H3"/>|

  defp paths("code"),
    do:
      ~S|<path d="m16 18 6-6-6-6"/>| <>
        ~S|<path d="m8 6-6 6 6 6"/>|

  defp paths("contrast"),
    do:
      ~S|<circle cx="12" cy="12" r="10"/>| <>
        ~S|<path d="M12 18a6 6 0 0 0 0-12z"/>|

  defp paths("copy"),
    do:
      ~S|<rect width="14" height="14" x="8" y="8" rx="2" ry="2"/>| <>
        ~S|<path d="M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2"/>|

  defp paths("check"),
    do: ~S|<path d="M20 6 9 17l-5-5"/>|

  defp paths("download"),
    do:
      ~S|<path d="M12 15V3"/>| <>
        ~S|<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/>| <>
        ~S|<path d="m7 10 5 5 5-5"/>|

  defp paths("monitor"),
    do:
      ~S|<rect width="20" height="14" x="2" y="3" rx="2"/>| <>
        ~S|<line x1="8" x2="16" y1="21" y2="21"/>| <>
        ~S|<line x1="12" x2="12" y1="17" y2="21"/>|

  defp paths("folder-open"),
    do:
      ~S|<path d="m6 14 1.5-2.9A2 2 0 0 1 9.24 10H20a2 2 0 0 1 1.94 2.5l-1.54 6a2 2 0 0 1-1.95 1.5H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h3.9a2 2 0 0 1 1.69.9l.81 1.2a2 2 0 0 0 1.67.9H18a2 2 0 0 1 2 2v2"/>|

  defp paths("x"),
    do:
      ~S|<path d="M18 6 6 18"/>| <>
        ~S|<path d="m6 6 12 12"/>|

  defp paths("circle-check"),
    do:
      ~S|<circle cx="12" cy="12" r="10"/>| <>
        ~S|<path d="m16 9-5.5 5.5L8 12"/>|

  defp paths("triangle-alert"),
    do:
      ~S|<path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3"/>| <>
        ~S|<path d="M12 9v4"/>| <>
        ~S|<path d="M12 17h.01"/>|
end
