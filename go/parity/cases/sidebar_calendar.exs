defmodule Parity.Cases.SidebarCalendar do
  use Parity.Cases
  import MojaUI.Components.SidebarCalendar

  def cases do
    assigns = %{
      groups: [
        %{
          id: "cal",
          label: "Calendars",
          items: [
            %{id: "work", label: "Work", checked: true},
            %{id: "home", label: "Home", checked: false}
          ]
        }
      ]
    }

    [
      {"calendar with date and groups",
       ~H"""
       <.sidebar_calendar
         id="scal"
         brand="Plan"
         value="2026-10-16"
         on_date_change="day"
         groups={@groups}
         on_toggle="tog"
       >
         <p>Agenda</p>
       </.sidebar_calendar>
       """},
      {"custom panel with breadcrumb",
       ~H"""
       <.sidebar_calendar id="scal2" breadcrumb={[%{label: "Files"}]} cookie={false} shortcut={false}>
         <:panel :let={sb}>
           <p id={"p" <> sb.suffix}>Custom</p>
         </:panel>
         <p>Body</p>
       </.sidebar_calendar>
       """}
    ]
  end
end
