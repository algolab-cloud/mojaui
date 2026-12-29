defmodule MojaUI.Components.Progress do
  @moduledoc """
  A bar that shows how far a task has got, or that it is working.

  Markup only, no JavaScript. It is a `role="progressbar"` with `aria-valuemin`,
  `aria-valuemax` and `aria-valuenow`, on shadcn/ui new-york v4's track
  (`h-2 rounded-full bg-primary/20`) and indicator (`bg-primary`).

      <.progress value={@percent} label="Uploading photos" />
      <.progress value={30} max={50} label="Steps done" />
      <.progress value={nil} label="Preparing the report" />

  `label` is required, because a bar has no text of its own: it becomes the
  `aria-label`. Rendering without it raises an `ArgumentError`. When the same
  words are visible near the bar, repeat them in `label`.

  `value` is a number from `0` to `max` (a larger value shows a full bar, a
  smaller one an empty bar, and `aria-valuenow` is clamped the same way). With
  `value={nil}` the task has started but its length is not known: the bar is
  *indeterminate*, `aria-valuenow` is left out, as ARIA asks, and the indicator
  travels. It stops under `prefers-reduced-motion`, and the indicator stays
  as a static segment.

  The indicator is as wide as the value, from the start edge, so it fills from
  the right in `dir="rtl"`. shadcn moves a full-width indicator with
  `translateX`; a width keeps the same look and needs no `rtl:` rule.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable. A screen reader reads the label and
  the percentage as the user reaches the bar.
  """
  use MojaUI.Component

  @moja_ui_name "progress"

  attr :value, :any,
    default: 0,
    doc: "A number from 0 to `max`, or `nil` for an indeterminate bar."

  attr :max, :any, default: 100, doc: "The value at which the bar is full. Above 0."

  attr :label, :string,
    default: nil,
    doc: "The accessible name (`aria-label`). Required: a bar has no text of its own."

  attr :size, :string,
    default: "default",
    values: ~w(sm default lg),
    doc: "The height: `sm` is 4 px, `default` 8 px and `lg` 12 px."

  attr :tone, :string,
    default: "primary",
    values: ~w(primary neutral success destructive),
    doc: "The colour of the bar and its track."

  attr :animate, :boolean,
    default: false,
    doc: "The bar fills from nothing when it first shows. A later change always moves."

  attr :class, :any, default: nil
  attr :rest, :global, doc: "Spread on the track: `id`, `aria-describedby`, `aria-valuetext`."

  def progress(assigns) do
    require_label!(assigns)
    max = number!(assigns.max, :max)
    value = assigns.value && clamp(number!(assigns.value, :value), max)

    assigns =
      assigns
      |> assign(:max_attr, format(max))
      |> assign(:now, value && format(value))
      |> assign(
        :indicator_attrs,
        if(value, do: %{style: "width: #{format(Float.round(value / max * 100, 2))}%"}, else: %{})
      )
      |> assign(
        :state,
        cond do
          is_nil(value) -> "indeterminate"
          value >= max -> "complete"
          true -> "loading"
        end
      )

    ~H"""
    <div
      role="progressbar"
      aria-label={@label}
      aria-valuemin="0"
      aria-valuemax={@max_attr}
      aria-valuenow={@now}
      data-slot="progress"
      data-state={@state}
      class={
        cn(["relative w-full overflow-hidden rounded-full", height(@size), track(@tone), @class])
      }
      {@rest}
    >
      <div
        data-slot="progress-indicator"
        {@indicator_attrs}
        class={
          cn([
            "h-full rounded-full transition-[width] duration-(--motion-slow) ease-enter",
            fill(@tone),
            @animate && @state != "indeterminate" && "animate-fill",
            @state == "indeterminate" &&
              "absolute inset-y-0 start-0 w-2/5 animate-travel motion-reduce:animate-none"
          ])
        }
      />
    </div>
    """
  end

  defp height("sm"), do: "h-1"
  defp height("default"), do: "h-2"
  defp height("lg"), do: "h-3"

  # Literal class names, so Tailwind's scanner sees each one.
  defp track("primary"), do: "bg-primary/20"
  defp track("neutral"), do: "bg-muted"
  defp track("success"), do: "bg-success/20"
  defp track("destructive"), do: "bg-destructive/20"

  defp fill("primary"), do: "bg-primary"
  defp fill("neutral"), do: "bg-muted-foreground"
  defp fill("success"), do: "bg-success"
  defp fill("destructive"), do: "bg-destructive"

  defp require_label!(%{label: label}) when label in [nil, ""] do
    raise ArgumentError,
          "<.progress> has no visible text, so it needs a `label` (its accessible name). " <>
            "Add label={dgettext(\"moja_ui\", \"…\")}."
  end

  defp require_label!(_assigns), do: :ok

  defp number!(value, _name) when is_number(value) and value > 0, do: value

  defp number!(value, :value) when is_number(value), do: value

  defp number!(value, name) do
    raise ArgumentError,
          "<.progress #{name}=#{inspect(value)}> must be a number" <>
            if(name == :max, do: " above 0", else: "") <> "."
  end

  defp clamp(value, max), do: value |> max(0) |> min(max)

  defp format(number) when is_integer(number), do: Integer.to_string(number)

  defp format(number) when is_float(number) do
    if number == Float.round(number, 0),
      do: number |> trunc() |> Integer.to_string(),
      else: Float.to_string(number)
  end
end
