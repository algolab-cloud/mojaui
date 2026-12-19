defmodule MojaUI.Components.Alert do
  @moduledoc """
  A short message that stands out from the page: a tip, a result, a problem.

  Class A: markup only, no JavaScript. Three parts, as in shadcn/ui new-york v4:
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

  The `icon` slot is optional. When it is there the icon takes its own column
  (`size-4`, in the colour of the text); without it the text uses the full width.

  The role says how loud the message is. A `default` alert is `role="status"`:
  a polite live region, read when it appears but not interrupting. A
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

  @moja_ui_name "alert"

  # The class strings of the shadcn/ui new-york v4 `alert` registry item, in
  # order, with one change: the destructive description is `text-destructive`,
  # not `text-destructive/90`. At 90 % the description is 4.4:1 on the light
  # card, under the 4.5:1 that axe and WCAG 1.4.3 ask of 14 px text
  # (docs/decisions/M2-03-alert-destructive-contrast.md). `has-[>svg]` and `[&>svg]` need the icon to be a direct child of the
  # alert, which the `icon` slot guarantees.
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
            "[&>svg]:text-current"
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

  attr :variant, :string, default: "default", values: ~w(default destructive)

  attr :role, :string,
    default: nil,
    doc: "`status` for `default`, `alert` for `destructive`, unless you pass one."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :icon, doc: "An optional icon, usually `<.icon name=\"info\" />`. Decorative."
  slot :inner_block, required: true

  def alert(assigns) do
    assigns =
      assigns
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))
      |> assign(:live_role, assigns.role || default_role(assigns.variant))

    ~H"""
    <div
      role={@live_role}
      data-slot="alert"
      data-variant={@variant}
      class={@classes}
      {@rest}
    >
      {render_slot(@icon)}{render_slot(@inner_block)}
    </div>
    """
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
