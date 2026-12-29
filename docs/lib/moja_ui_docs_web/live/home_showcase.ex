defmodule MojaUIDocsWeb.HomeShowcase do
  @moduledoc """
  The large components on the home page, one at a time: an example of each works
  here as it does on its own page. Only the chosen one is drawn.
  """
  use Phoenix.LiveComponent
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Segmented, only: [segmented_tabs: 1]

  alias MojaUI.Examples

  @shown [
    {"event_calendar", Examples.EventCalendar.Team},
    {"gantt", Examples.Gantt.Project},
    {"kanban", Examples.Kanban.Basic},
    {"data_table", Examples.DataTable.Parcels},
    {"spreadsheet", Examples.Spreadsheet.Budget}
  ]

  @doc "The names of the components that are shown."
  def names, do: Enum.map(@shown, &elem(&1, 0))

  @impl true
  def mount(socket), do: {:ok, assign(socket, :shown, "event_calendar")}

  @impl true
  def handle_event("show", %{"value" => name}, socket) do
    if name in names(), do: {:noreply, assign(socket, :shown, name)}, else: {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    {_, module} = List.keyfind(@shown, assigns.shown, 0)
    assigns = assign(assigns, module: module, items: items())

    ~H"""
    <div id={@id}>
      <div class="flex flex-wrap items-center justify-between gap-3">
        <.segmented_tabs
          label={dgettext("pages", "Component to try")}
          value={@shown}
          items={@items}
          on_change="show"
          target={@myself}
        />
        <.button navigate={"/components/#{@shown}"} variant="ghost" size="sm" class="max-sm:-ms-2.5">
          {dgettext("pages", "All examples and the code")}
          <.icon name="arrow-right" class="rtl:-scale-x-100" />
        </.button>
      </div>
      <p class="mt-4 text-sm text-pretty text-muted-foreground" aria-live="polite">
        {about(@shown)}
      </p>
      <div class="mt-4 min-h-112 min-w-0 *:p-0" data-shown={@shown}>
        <.live_component
          module={@module}
          id={"showcase-#{@shown}"}
          query={%{}}
          this_page="/"
          next_page="/"
          {if @shown == "event_calendar", do: [view: "week"], else: []}
        />
      </div>
    </div>
    """
  end

  defp items do
    [
      %{value: "event_calendar", label: dgettext("pages", "Calendar")},
      %{value: "gantt", label: dgettext("pages", "Gantt")},
      %{value: "kanban", label: dgettext("pages", "Board")},
      %{value: "data_table", label: dgettext("pages", "Table")},
      %{value: "spreadsheet", label: dgettext("pages", "Spreadsheet")}
    ]
  end

  defp about("event_calendar"),
    do:
      dgettext(
        "pages",
        "Drag an event to another time, pull its end, or take hold of it with the keys."
      )

  defp about("gantt"),
    do:
      dgettext(
        "pages",
        "Tasks with links, milestones and what is late. Move a bar, and choose days, weeks or months."
      )

  defp about("kanban"),
    do: dgettext("pages", "Cards go from column to column by mouse, by finger and by keys.")

  defp about("data_table"),
    do:
      dgettext(
        "pages",
        "Ten thousand rows, drawn as you scroll. Take a row by its grip and put it somewhere else."
      )

  defp about("spreadsheet"),
    do: dgettext("pages", "Choose cells, type, copy from your own spreadsheet, fill and undo.")
end
