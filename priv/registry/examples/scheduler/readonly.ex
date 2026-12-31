defmodule MojaUI.Examples.Scheduler.Readonly do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Scheduler

  def title, do: dgettext("examples", "Only to look at")

  def description,
    do:
      dgettext(
        "examples",
        "Without events for the server nothing moves. Two bookings that do not fit are marked."
      )

  def full?, do: true

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-4">
      <.scheduler
        id={"#{@id}-board"}
        label={dgettext("examples", "Shifts")}
        date={~D[2026-12-29]}
        view="week"
        week_starts_on={1}
        weekends={false}
        now={~N[2026-12-29 10:40:00]}
        time_format="12"
        resources={[
          %{value: "asha", label: "Asha K.", avatar: true},
          %{value: "juma", label: "Juma R.", avatar: true}
        ]}
        events={[
          %{
            value: "a",
            label: dgettext("examples", "Shop"),
            resource: "asha",
            tone: "chart-1",
            start: ~N[2026-12-28 08:00:00],
            end: ~N[2026-12-28 16:00:00]
          },
          %{
            value: "b",
            label: dgettext("examples", "Office"),
            resource: "asha",
            tone: "chart-2",
            start: ~N[2026-12-29 08:00:00],
            end: ~N[2026-12-29 15:00:00]
          },
          %{
            value: "c",
            label: dgettext("examples", "Shop"),
            resource: "asha",
            tone: "chart-1",
            start: ~N[2026-12-29 12:00:00],
            end: ~N[2026-12-29 18:00:00]
          },
          %{
            value: "d",
            label: dgettext("examples", "Leave"),
            resource: "juma",
            tone: "muted",
            start: ~D[2026-12-29],
            end: ~D[2026-12-31]
          }
        ]}
      />
    </div>
    """
  end
end
