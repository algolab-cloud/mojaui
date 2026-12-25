defmodule MojaUI.Examples.Trace.Status do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "Status")

  def description,
    do:
      dgettext(
        "examples",
        "Done, running, error and pending, each with an icon and a spoken word."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.trace label={dgettext("examples", "Order steps")}>
        <.trace_step title={dgettext("examples", "Payment checked")} status="done" duration="1 s" />
        <.trace_step title={dgettext("examples", "Packing")} status="running" />
        <.trace_step title={dgettext("examples", "Text message failed")} status="error" />
        <.trace_step title={dgettext("examples", "Delivery")} status="pending" />
      </.trace>
    </div>
    """
  end
end
