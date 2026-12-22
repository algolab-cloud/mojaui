defmodule MojaUI.Components.SidebarCalendar do
  @moduledoc """
  An app's page with a calendar and lists to tick in the sidebar, showing the chosen day.

  A block, class A. The frame is `sidebar_simple`'s. The sidebar holds a
  `calendar` with lists under it, such as calendars to show or filters; the
  header names the chosen day and the page shows it. The host holds the day and
  what is ticked. On a phone the sidebar is a sheet.

      <.sidebar_calendar id="app" value={@day} on_date_change="day" groups={@groups}
        on_toggle="toggle" user={@user}>
        …the chosen day…
      </.sidebar_calendar>

  `:panel` takes the place of the calendar and the lists, for anything else the
  sidebar should hold, such as a tree of files. It is drawn twice, beside the
  page and in the sheet: add the `:let`'s `suffix` to any `id` in it. Give
  `breadcrumb` too, as there is then no chosen day.
  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Ctrl + B`, `⌘ + B` | Collapses or expands the sidebar; on a phone, opens or closes the sheet |
  | `Tab` | Moves through the trigger, the breadcrumb, the sidebar's links and the account button |
  | `Enter`, `Space` | On the account button, opens its menu |
  | `Escape` | Closes the account menu, or the sheet on a phone |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Calendar, only: [calendar: 1]
  import MojaUI.Components.Checkbox, only: [checkbox: 1]
  import MojaUI.Components.Sidebar
  import MojaUI.Components.SidebarSimple, only: [sidebar_layout: 1, layout: 2]

  @moja_ui_name "sidebar_calendar"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :value, :any, default: nil, doc: "The chosen day: a `Date` or `\"2026-10-16\"`."
  attr :month, :any, default: nil, doc: "As on `calendar`."
  attr :on_date_change, :any, default: nil, doc: "As `calendar`'s `on_change`; sends `value`."

  attr :groups, :list,
    default: [],
    doc:
      "The lists to tick: `%{id: …, label: …, items: […]}`, each item `%{id: …, label: …, checked: …}`."

  attr :on_toggle, :any, default: nil, doc: "Sends `group` and `id` when one is ticked."
  attr :brand, :string, default: nil, doc: "The name at the top of the sidebar."
  attr :brand_note, :string, default: nil, doc: "A small line under `brand`."
  attr :brand_icon, :string, default: "layout-dashboard", doc: "The icon beside `brand`."

  attr :user, :map,
    default: nil,
    doc: "Who is signed in: `%{name: …, email: …}`. Shows the account button."

  attr :breadcrumb, :list,
    default: nil,
    doc:
      "The path in the header: `%{label: …}` maps with `navigate`, `patch` or `href`. " <>
        "The last one is the current page. Defaults to the current item."

  attr :open, :boolean, default: true, doc: "Expanded or collapsed, as on `sidebar`."
  attr :on_open_change, :any, default: nil, doc: "As on `sidebar`."
  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :cookie, :any, default: "sidebar_state", doc: "As on `sidebar`; `false` keeps none."
  attr :shortcut, :any, default: "b", doc: "As on `sidebar`; `false` for none."
  attr :label, :string, default: nil, doc: "The navigation's name. Defaults to \"Main menu\"."
  attr :sidebar_class, :any, default: nil, doc: "Merged onto the sidebar's container."
  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :account_menu, doc: "`dropdown_menu_item`s of the account button."
  slot :actions, doc: "Buttons at the end of the header."
  slot :inner_block, required: true, doc: "The page."
  slot :panel, doc: "In place of the calendar and the lists."

  def sidebar_calendar(assigns) do
    frame = layout(Map.put(assigns, :current, nil), [])
    frame = %{frame | breadcrumb: assigns.breadcrumb || day_path(assigns.value)}
    assigns = assign(assigns, :frame, frame)

    ~H"""
    <.sidebar_layout {@frame} landmark={false}>
      <:nav :let={sb}>
        <%= if @panel != [] do %>
          {render_slot(@panel, sb)}
        <% else %>
          <.sidebar_group class="border-b border-sidebar-border">
            <.calendar
              id={"#{@id}-calendar" <> sb.suffix}
              value={@value}
              month={@month}
              on_change={@on_date_change}
              target={@target}
              class="mx-auto bg-transparent p-0"
            />
          </.sidebar_group>
          <.sidebar_group :for={group <- @groups} class="py-1">
            <.sidebar_group_label>{group.label}</.sidebar_group_label>
            <ul>
              <li :for={item <- group.items}>
                <label class="flex h-8 items-center gap-2 rounded-md px-2 text-sm hover:bg-sidebar-accent max-md:h-10">
                  <.checkbox
                    id={"#{@id}-#{group.id}-#{item.id}" <> sb.suffix}
                    checked={item[:checked] == true}
                    hidden_input={false}
                    phx-click={@on_toggle}
                    phx-target={@target}
                    phx-value-group={group.id}
                    phx-value-id={item.id}
                  />
                  <span class="truncate">{item.label}</span>
                </label>
              </li>
            </ul>
          </.sidebar_group>
        <% end %>
      </:nav>
      {render_slot(@inner_block)}
    </.sidebar_layout>
    """
  end

  defp day_path(nil), do: []
  defp day_path(%Date{} = day), do: [%{label: "#{day.day} #{month_name(day.month)} #{day.year}"}]
  defp day_path(day), do: day_path(Date.from_iso8601!(day))

  defp month_name(1), do: dgettext("moja_ui", "January")
  defp month_name(2), do: dgettext("moja_ui", "February")
  defp month_name(3), do: dgettext("moja_ui", "March")
  defp month_name(4), do: dgettext("moja_ui", "April")
  defp month_name(5), do: dgettext("moja_ui", "May")
  defp month_name(6), do: dgettext("moja_ui", "June")
  defp month_name(7), do: dgettext("moja_ui", "July")
  defp month_name(8), do: dgettext("moja_ui", "August")
  defp month_name(9), do: dgettext("moja_ui", "September")
  defp month_name(10), do: dgettext("moja_ui", "October")
  defp month_name(11), do: dgettext("moja_ui", "November")
  defp month_name(12), do: dgettext("moja_ui", "December")
end
