defmodule MojaUI.Examples.Stat.Framed do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Stat

  def title, do: dgettext("examples", "Framed band")

  def description,
    do: dgettext("examples", "The same figures inside one frame.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.stat_band id={"#{@id}-band"} cols={3} framed>
        <.stat
          label={dgettext("examples", "Revenue")}
          prefix="TZS"
          value="4,210,000"
          delta="8%"
          delta_dir="up"
        />
        <.stat
          label={dgettext("examples", "Refunds")}
          prefix="TZS"
          value="120,000"
          delta="2%"
          delta_dir="up"
          delta_good="down"
          tone="alert"
        />
        <.stat
          label={dgettext("examples", "Average call")}
          value="3.4"
          unit={dgettext("examples", "min")}
        />
      </.stat_band>
    </div>
    """
  end
end
