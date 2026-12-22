defmodule MojaUI.Components.SidebarColumns do
  @moduledoc """
  An app's page with a sidebar of two columns: the sections, and the list of the chosen one.

  A block, class A. The frame is `sidebar_simple`'s. A narrow column of icons
  chooses a section; beside it is that section's list, with a search field and
  an "Unread only" switch where the host gives them. Collapsed, only the icons
  stay, and choosing one opens it again. On a phone it is one sheet: the
  sections first, then the list. The host holds the section, the list and the
  filters.

      <.sidebar_columns id="app" sections={@sections} section={@section} on_section="section"
        entries={@entries} search={@q} on_search="search" user={@user}>
        …what is open…
      </.sidebar_columns>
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

  import MojaUI.Components.Badge, only: [badge: 1]
  import MojaUI.Components.DataList
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.SidebarSimple, only: [sidebar_layout: 1, layout: 2]
  import MojaUI.Components.Switch, only: [switch: 1]

  alias Phoenix.LiveView.JS

  @moja_ui_name "sidebar_columns"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :sections, :list,
    required: true,
    doc: "`%{id: …, label: …, icon: …}` maps: the narrow column."

  attr :section, :any, default: nil, doc: "The `id` of the chosen section."

  attr :on_section, :any,
    required: true,
    doc: "An event name or a `%JS{}`; sends the section's `id`."

  attr :entries, :list,
    default: [],
    doc:
      "The list of the chosen section: `%{title: …}` maps, with `sub`, `value`, `unread`, " <>
        "`current` and `navigate`, `patch` or `href`."

  attr :search, :string, default: nil, doc: "What is searched for. `nil` leaves the field out."
  attr :on_search, :any, default: nil, doc: "The search form's `phx-change`; sends `q`."

  attr :unread, :boolean,
    default: nil,
    doc: "Whether only unread ones show. `nil` leaves the switch out."

  attr :on_unread, :any, default: nil, doc: "An event name or a `%JS{}` for the switch."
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

  def sidebar_columns(assigns) do
    ~H"""
    <.sidebar_layout
      {layout(Map.put(assigns, :current, @section), @sections)}
      collapsible="icon"
      width="22rem"
      landmark={false}
    >
      <:nav :let={sb}>
        <div class={["flex min-h-0 flex-1", sb.mobile && "flex-col"]}>
          <nav
            aria-label={@label || dgettext("moja_ui", "Sections")}
            class={[
              "flex shrink-0 flex-col gap-1 p-2",
              !sb.mobile && "w-(--sidebar-width-icon) group-data-[collapsible=offcanvas]:hidden",
              !sb.mobile && "border-e border-sidebar-border group-data-[collapsible=icon]:border-e-0",
              sb.mobile && "border-b border-sidebar-border"
            ]}
          >
            <button
              :for={s <- @sections}
              type="button"
              id={"#{@id}-section-#{s.id}" <> sb.suffix}
              title={!sb.mobile && s.label}
              aria-current={s.id == @section && "true"}
              phx-click={press(@on_section, @target, "##{@id}-sidebar", sb.mobile)}
              phx-value-id={s.id}
              class={[
                "flex items-center gap-2 rounded-md text-sm hover:bg-sidebar-accent hover:text-sidebar-accent-foreground aria-[current]:bg-sidebar-accent aria-[current]:font-medium aria-[current]:text-sidebar-accent-foreground",
                if(sb.mobile, do: "h-10 px-2", else: "size-8 justify-center")
              ]}
            >
              <.icon name={s.icon} />
              <span class={!sb.mobile && "sr-only"}>{s.label}</span>
            </button>
          </nav>
          <div
            id={"#{@id}-list" <> sb.suffix}
            data-slot="section-list"
            class={[
              "flex min-w-0 flex-1 flex-col",
              !sb.mobile && "group-data-[collapsible=icon]:hidden"
            ]}
          >
            <div class="flex flex-col gap-2 p-3">
              <div class="flex min-h-8 items-center justify-between gap-2">
                <h2 class="truncate text-sm font-medium">{title(@sections, @section)}</h2>
                <label
                  :if={@unread != nil}
                  class="flex shrink-0 items-center gap-2 text-xs max-md:min-h-10"
                >
                  {dgettext("moja_ui", "Unread only")}
                  <.switch
                    id={"#{@id}-unread" <> sb.suffix}
                    checked={@unread}
                    hidden_input={false}
                    phx-click={@on_unread}
                    phx-target={@target}
                  />
                </label>
              </div>
              <form
                :if={@search != nil}
                id={"#{@id}-search" <> sb.suffix}
                phx-change={@on_search}
                phx-submit={@on_search}
                phx-target={@target}
              >
                <.input
                  id={"#{@id}-q" <> sb.suffix}
                  type="search"
                  name="q"
                  value={@search}
                  aria-label={dgettext("moja_ui", "Search")}
                  placeholder={dgettext("moja_ui", "Search")}
                  phx-debounce="300"
                  class="h-8 bg-background max-md:h-10"
                />
              </form>
            </div>
            <p :if={@entries == []} class="px-3 py-2 text-sm text-muted-foreground">
              {dgettext("moja_ui", "Nothing yet")}
            </p>
            <.data_list :if={@entries != []} framed={false} class="border-t border-sidebar-border">
              <.data_list_item
                :for={e <- @entries}
                class="px-3"
                title={e.title}
                value={e[:value]}
                sub={e[:sub]}
                current={e[:current] == true}
                navigate={e[:navigate]}
                patch={e[:patch]}
                href={e[:href]}
              >
                <:footer_start :if={e[:unread]}>
                  <.badge variant="secondary">{dgettext("moja_ui", "Unread")}</.badge>
                </:footer_start>
              </.data_list_item>
            </.data_list>
          </div>
        </div>
      </:nav>
      {render_slot(@inner_block)}
    </.sidebar_layout>
    """
  end

  defp title(sections, id), do: Enum.find_value(sections, &(&1.id == id && &1.label))

  # A section chosen on the collapsed rail opens the sidebar. In the sheet it is
  # open already.
  defp press(event, target, sidebar, mobile?) do
    js =
      case event do
        %JS{} = js -> js
        event when target == nil -> JS.push(event)
        event -> JS.push(event, target: target)
      end

    if mobile?, do: js, else: MojaUI.JS.open(js, sidebar)
  end
end
