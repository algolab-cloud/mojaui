defmodule MojaUI.Examples.Trace.Sheet do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sheet
  import MojaUI.Components.Trace

  def title, do: dgettext("examples", "In a sheet")

  def description,
    do: dgettext("examples", "A long run fits a side panel.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.sheet id={"#{@id}-sheet"}>
        <.sheet_trigger for={"#{@id}-sheet"} variant="outline">
          {dgettext("examples", "Activity")}
        </.sheet_trigger>
        <.sheet_content for={"#{@id}-sheet"}>
          <.sheet_header>
            <.sheet_title for={"#{@id}-sheet"}>{dgettext("examples", "Activity")}</.sheet_title>
            <.sheet_description for={"#{@id}-sheet"}>
              {dgettext("examples", "Today, newest last.")}
            </.sheet_description>
          </.sheet_header>
          <div class="px-4">
            <.trace label={dgettext("examples", "Activity")}>
              <.trace_step :for={n <- 1..6} title={dgettext("examples", "Call %{n} answered", n: n)} />
            </.trace>
          </div>
        </.sheet_content>
      </.sheet>
    </div>
    """
  end
end
