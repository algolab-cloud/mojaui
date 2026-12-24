defmodule MojaUI.Examples.Trace.Dialog do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Dialog
  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "In a dialog")

  def description,
    do: dgettext("examples", "Keep the steps out of the way until someone asks.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.dialog id={"#{@id}-dialog"}>
        <.dialog_trigger for={"#{@id}-dialog"}>
          {dgettext("examples", "See how it was done")}
        </.dialog_trigger>
        <.dialog_content for={"#{@id}-dialog"}>
          <.dialog_header>
            <.dialog_title for={"#{@id}-dialog"}>{dgettext("examples", "Steps")}</.dialog_title>
            <.dialog_description for={"#{@id}-dialog"}>
              {dgettext("examples", "What happened to this request.")}
            </.dialog_description>
          </.dialog_header>
          <.trace label={dgettext("examples", "Steps")}>
            <.trace_step title={dgettext("examples", "Request received")} />
            <.trace_step title={dgettext("examples", "Sent to the front desk")} />
          </.trace>
        </.dialog_content>
      </.dialog>
    </div>
    """
  end
end
