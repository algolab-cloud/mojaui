defmodule MojaUI.Components.Alert do
  @moduledoc """
  A short message that stands out from the page: a tip, a result, a problem.

  Markup only, no JavaScript. Three parts, as in shadcn/ui new-york v4:
  `alert/1`, `alert_title/1` and `alert_description/1`, with an optional icon.

      <.alert>
        <:icon><.icon name="info" /></:icon>
        <.alert_title>Heads up</.alert_title>
        <.alert_description>You can add components to your app.</.alert_description>
      </.alert>

      <.alert variant="destructive">
        <:icon><.icon name="circle-alert" /></:icon>
        <.alert_title>Payment failed</.alert_title>
        <.alert_description>Check the card details and try again.</.alert_description>
      </.alert>

  `success`, `warning` and `info` are a light tint with a coloured icon; the text
  keeps the colour of the page.

  The `icon` slot is optional. When it is there the icon takes its own column
  (`size-4`, in the colour of the text); without it the text uses the full width.

  The role says how loud the message is. Every alert but `destructive` is
  `role="status"`: a polite live region, read when it appears but not interrupting. A
  `destructive` alert is `role="alert"`: assertive, read at once. Pass `role` to
  choose another. An alert that is already on the page when it loads is not
  announced either way; a live region announces what is *added* to it, so show
  a result with `:if={@saved}`.

  This one component is also the inline notice for feedback under a page header
  (saved, failed, heads-up): a title or a description alone is enough.

  ## Keyboard

  Pattern: Alert

  No keys of its own. It is not focusable and takes no action.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "alert"

  # The class strings of the shadcn/ui new-york v4 `alert` registry item, in
  # order, with one change: the destructive description is `text-destructive`,
  # not `text-destructive/90`. At 90 % the description is 4.4:1 on the light
  # card, under the 4.5:1 that axe and WCAG 1.4.3 ask of 14 px text.
  # `has-[>svg]` and `[&>svg]` need the icon to be a direct child of the alert,
  # which the `icon` slot guarantees.
  @styles [
    base:
      "relative grid w-full grid-cols-[0_1fr] items-start gap-y-0.5 rounded-lg border px-4 py-3 " <>
        "text-sm has-[>svg]:grid-cols-[calc(var(--spacing)*4)_1fr] has-[>svg]:gap-x-3 " <>
        "[&>svg]:size-4 [&>svg]:translate-y-0.5 [&>svg]:text-current",
    variants: [
      variant: %{
        "default" => "bg-card text-card-foreground",
        "destructive" =>
          "bg-card text-destructive *:data-[slot=alert-description]:text-destructive " <>
            "[&>svg]:text-current",
        "success" =>
          "border-success/20 bg-success/5 text-foreground " <>
            "*:data-[slot=alert-description]:text-foreground [&>svg]:text-success",
        "warning" =>
          "border-warning/25 bg-warning/5 text-foreground " <>
            "*:data-[slot=alert-description]:text-foreground [&>svg]:text-warning",
        "info" =>
          "border-info/20 bg-info/5 text-foreground " <>
            "*:data-[slot=alert-description]:text-foreground [&>svg]:text-info"
      }
    ],
    defaults: [variant: "default"]
  ]

  @doc """
  The classes of a variant, as one merged string, so another component can wear
  an alert's look.

      alert_variants(variant: "destructive")
  """
  @spec alert_variants(keyword() | map()) :: String.t()
  def alert_variants(opts \\ []), do: variants(@styles, opts)

  attr :variant, :string,
    default: "default",
    values: ~w(default destructive success warning info),
    doc: "`success`, `warning` and `info` are light tints with a coloured icon."

  attr :role, :string,
    default: nil,
    doc: "`alert` for `destructive`, `status` for the others, unless you pass one."

  attr :id, :string, default: nil, doc: "Required with `dismissible`."

  attr :dismissible, :boolean,
    default: false,
    doc: "A close button that fades the alert away in the browser."

  attr :on_dismiss, :any,
    default: nil,
    doc: "Event name or `%JS{}`, sent when it is dismissed. Remove the alert on the server then."

  attr :target, :any, default: nil, doc: "`phx-target` for `on_dismiss`."

  attr :animate, :boolean,
    default: false,
    doc: "Fades and rises into place when it first shows, for an alert that arrives later."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :icon, doc: "An optional icon, usually `<.icon name=\"info\" />`. Decorative."
  slot :inner_block, required: true

  def alert(%{dismissible: true, id: nil}),
    do: raise(ArgumentError, "<.alert dismissible> needs an `id`, to know what to close")

  def alert(assigns) do
    assigns =
      assigns
      |> assign(
        :classes,
        cn([
          variants(@styles, assigns),
          assigns.dismissible && "pe-11",
          assigns.animate && "animate-enter",
          assigns.class
        ])
      )
      |> assign(:live_role, assigns.role || default_role(assigns.variant))

    ~H"""
    <div
      id={@id}
      role={@live_role}
      data-slot="alert"
      data-variant={@variant}
      class={@classes}
      {@rest}
    >
      {render_slot(@icon)}{render_slot(@inner_block)}
      <button
        :if={@dismissible}
        type="button"
        aria-label={dgettext("moja_ui", "Close")}
        phx-click={dismiss(@id, @on_dismiss, @target)}
        data-slot="alert-close"
        class="absolute end-2 top-2 inline-flex size-7 items-center justify-center rounded-sm text-muted-foreground transition-colors after:absolute after:-inset-1.5 hover:bg-foreground/5 hover:text-foreground"
      >
        <.icon name="x" class="size-4" />
      </button>
    </div>
    """
  end

  # The class stays in the browser for the length of the fade, and `hide` waits
  # as long. Without movement the alert goes at once: the transition is empty.
  defp dismiss(id, event, target) do
    js =
      JS.hide(
        to: "##{id}",
        time: 200,
        transition:
          {"transition-[opacity,scale] duration-(--motion-fast) ease-enter",
           "opacity-100 scale-100", "opacity-0 scale-95"}
      )

    case event do
      nil -> js
      %JS{ops: ops} -> %JS{js | ops: js.ops ++ ops}
      name -> if(target, do: JS.push(js, name, target: target), else: JS.push(js, name))
    end
  end

  defp default_role("destructive"), do: "alert"
  defp default_role(_variant), do: "status"

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def alert_title(assigns) do
    ~H"""
    <div
      data-slot="alert-title"
      class={cn(["col-start-2 line-clamp-1 min-h-4 font-medium tracking-tight", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def alert_description(assigns) do
    ~H"""
    <div
      data-slot="alert-description"
      class={
        cn([
          "col-start-2 grid justify-items-start gap-1 text-sm text-muted-foreground [&_p]:leading-relaxed",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end
end
