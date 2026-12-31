defmodule MojaUI.Examples.Scheduler.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Scheduler

  def title, do: dgettext("examples", "Looks and heights")

  def description,
    do:
      dgettext(
        "examples",
        "`variant` is `soft`, `outline` or `edge`, and `size` is `sm`, `default` or `lg`. What is in a booking can be yours too."
      )

  def full?, do: true

  defp rows,
    do: [
      %{value: "1", label: dgettext("examples", "Desk 1")},
      %{value: "2", label: dgettext("examples", "Desk 2")}
    ]

  defp events do
    [
      event("a", dgettext("examples", "Loan"), "chart-1", "1", 9, 11),
      event("b", dgettext("examples", "New account"), "chart-2", "1", 13, 15),
      event("c", dgettext("examples", "Card"), "chart-4", "2", 10, 12),
      event("d", dgettext("examples", "Savings"), "chart-3", "2", 14, 17)
    ]
  end

  defp event(value, label, tone, row, from, to) do
    %{
      value: value,
      label: label,
      note: "Asha K.",
      tone: tone,
      resource: row,
      start: NaiveDateTime.new!(~D[2026-12-29], Time.new!(from, 0, 0)),
      end: NaiveDateTime.new!(~D[2026-12-29], Time.new!(to, 0, 0))
    }
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full gap-6 p-4">
      <.scheduler
        :for={{variant, size} <- [{"soft", "sm"}, {"outline", "default"}, {"edge", "lg"}]}
        id={"#{@id}-#{variant}"}
        label={variant}
        resources={rows()}
        events={events()}
        date={~D[2026-12-29]}
        view="day"
        now_line={false}
        first_hour={8}
        last_hour={18}
        name_width="8rem"
        variant={variant}
        size={size}
      />
      <.scheduler
        id={"#{@id}-own"}
        label={dgettext("examples", "Your own content")}
        resources={rows()}
        events={events()}
        date={~D[2026-12-29]}
        view="day"
        now_line={false}
        first_hour={8}
        last_hour={18}
        name_width="8rem"
        time_format="12"
      >
        <:event :let={event}>
          <span class="block truncate">{event.note}</span>
          <span class="block truncate font-semibold">{event.label}</span>
        </:event>
      </.scheduler>
    </div>
    """
  end
end
