defmodule MojaUI.Components.Spinner do
  @moduledoc """
  A spinning ring that says something is loading.

  Class A: markup only, no JavaScript. It is the Lucide `loader-circle` icon with
  `animate-spin`, and it is a live region: `role="status"` with an accessible
  name, so a screen reader announces "Loading" (in Kiswahili, "Inapakia") when it
  appears.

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

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "spinner"

  @styles [
    base: "animate-spin motion-reduce:animate-none",
    variants: [
      size: %{"sm" => "size-3", "default" => "size-4", "lg" => "size-6", "xl" => "size-8"}
    ],
    defaults: [size: "default"]
  ]

  attr :size, :string, default: "default", values: ~w(sm default lg xl)

  attr :label, :string,
    default: nil,
    doc: "The spoken name. Defaults to the translated word for \"Loading\"."

  attr :class, :any, default: nil
  attr :rest, :global

  def spinner(assigns) do
    assigns = assign(assigns, :classes, cn([variants(@styles, assigns), assigns.class]))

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
end
