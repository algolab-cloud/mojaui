defmodule MojaUI.Examples.Trace.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Icons start at the right.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-md">
      <.trace label="خطوات الطلب">
        <.trace_step title="تم الدفع" status="done" />
        <.trace_step title="قيد التجهيز" status="running" />
      </.trace>
    </div>
    """
  end
end
