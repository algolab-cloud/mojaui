defmodule MojaUI.Examples.Stat.Open do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Stat

  def title, do: dgettext("examples", "Open figures with mini graphs")

  def description,
    do: dgettext("examples", "Key figures in a row, without boxes.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.stat_band id={"#{@id}-band"} cols={4}>
        <.stat
          id={"#{@id}-calls"}
          label={dgettext("examples", "Calls today")}
          value="128"
          delta="12%"
          delta_dir="up"
          spark={[12, 18, 15, 22, 30, 28, 34]}
          spark_label={dgettext("examples", "Calls, last seven days")}
          note={dgettext("examples", "Answered by the line")}
        />
        <.stat
          id={"#{@id}-missed"}
          label={dgettext("examples", "Missed")}
          value="9"
          delta="3%"
          delta_dir="down"
          delta_good="down"
          spark={[14, 12, 13, 10, 11, 9, 9]}
          spark_label={dgettext("examples", "Missed calls, last seven days")}
        />
        <.stat
          id={"#{@id}-answer"}
          label={dgettext("examples", "Answer rate")}
          value="94.2"
          unit="%"
          tone="accent"
          spark={[88, 90, 91, 90, 93, 94, 94]}
        />
        <.stat
          id={"#{@id}-busy"}
          label={dgettext("examples", "Lines busy")}
          value="12"
          of="16"
          delta="1"
          delta_dir="flat"
        />
      </.stat_band>
    </div>
    """
  end
end
