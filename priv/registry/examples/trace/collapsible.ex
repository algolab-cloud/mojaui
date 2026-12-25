defmodule MojaUI.Examples.Trace.Collapsible do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "Collapsible steps")

  def description,
    do:
      dgettext(
        "examples",
        "A step with content opens and closes. Give it an id so it stays as the person left it."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.trace label={dgettext("examples", "Import steps")}>
        <.trace_step id={"#{@id}-read"} title={dgettext("examples", "Read the file")} duration="2 s">
          {dgettext("examples", "248 rows found, 3 of them empty.")}
        </.trace_step>
        <.trace_step
          id={"#{@id}-check"}
          title={dgettext("examples", "Checked the phone numbers")}
          duration="5 s"
          open
        >
          {dgettext("examples", "5 numbers have too few digits and were set aside.")}
        </.trace_step>
      </.trace>
    </div>
    """
  end
end
