defmodule MojaUI.Components.SidebarTeams do
  @moduledoc """
  An app's page with a sidebar for several teams: a team switcher, two levels, projects and an account menu.

  A block. The frame is `sidebar_simple`'s and the menu `sidebar_submenus`'s. It
  folds to a rail of icons, where the switcher shows the team's mark and a
  submenu opens beside its icon.

      <.sidebar_teams id="app" teams={@teams} team={@team} on_team="team"
        items={@items} current={@page} projects={@projects} user={@user}>
        <:project_menu :let={project}>
          <.dropdown_menu_item on_select="archive" value={project.id}>Archive</.dropdown_menu_item>
        </:project_menu>
        …the page…
      </.sidebar_teams>

  A team is `%{id: …, name: …, note: …, icon: …}`. `on_team` sends the
  chosen one's id as `value`; the host changes `team` and what it shows. With
  one team there is nothing to switch, and its name stands there alone.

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

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Sidebar
  import MojaUI.Components.SidebarSimple, only: [sidebar_brand: 1, sidebar_layout: 1, layout: 2]
  import MojaUI.Components.SidebarSubmenus, only: [nav_skeleton: 1, sub_nav: 1, trail: 2]

  @moja_ui_name "sidebar_teams"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :teams, :list,
    required: true,
    doc: "`%{id: …, name: …}` maps, with an optional `note` and `icon`."

  attr :team, :any, default: nil, doc: "The `id` of the team being shown. Defaults to the first."
  attr :on_team, :any, default: nil, doc: "Sends the chosen team's id as `value`."

  attr :items, :list,
    required: true,
    doc: "As on `sidebar_submenus`. Give each an `icon`: on the rail it is all there is."

  attr :current, :any, default: nil, doc: "The `id` of the item or project being shown."
  attr :items_title, :string, default: nil, doc: "A small heading over the items."

  attr :projects, :list,
    default: nil,
    doc:
      "`%{id: …, label: …, icon: …}` maps with `navigate`, `patch` or `href`. `[]` says there are none."

  attr :projects_title, :string, default: nil, doc: "Defaults to \"Projects\"."
  attr :loading, :boolean, default: false, doc: "Placeholders in place of the menu."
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

  slot :team_actions, doc: "`dropdown_menu_item`s under the teams, such as \"Add a team\"."
  slot :project_menu, doc: "`dropdown_menu_item`s of a project's menu. `:let` gives the project."

  def sidebar_teams(assigns) do
    items = assigns.items ++ (assigns.projects || [])
    crumbs = assigns.breadcrumb || trail(items, assigns.current)
    chosen = Enum.find(assigns.teams, hd(assigns.teams), &(&1.id == assigns.team))

    assigns =
      assign(assigns,
        frame: layout(Map.put(assigns, :breadcrumb, crumbs), []),
        chosen: chosen
      )

    ~H"""
    <.sidebar_layout {@frame} collapsible="icon" rail>
      <:head :let={sb}>
        <.sidebar_brand
          :if={length(@teams) == 1 && @team_actions == []}
          name={@chosen.name}
          note={@chosen[:note]}
          icon={@chosen[:icon] || "building-2"}
        />
        <.sidebar_menu :if={length(@teams) > 1 || @team_actions != []}>
          <.sidebar_menu_item>
            <.dropdown_menu
              id={"#{@id}-teams" <> sb.suffix}
              remount_on={{@chosen.id, @teams}}
              class="block w-full"
            >
              <.dropdown_menu_trigger class="flex w-full">
                <.sidebar_menu_button id={"#{@id}-team" <> sb.suffix} size="lg">
                  <span class="grid size-8 shrink-0 place-items-center rounded-md bg-sidebar-primary text-sidebar-primary-foreground">
                    <.icon name={@chosen[:icon] || "building-2"} />
                  </span>
                  <span class="grid min-w-0 flex-1 text-start leading-tight">
                    <span class="sr-only">{dgettext("moja_ui", "Team:")}</span>
                    <span class="truncate text-sm font-semibold">{@chosen.name}</span>
                    <span :if={@chosen[:note]} class="truncate text-xs text-muted-foreground">
                      {@chosen.note}
                    </span>
                  </span>
                  <.icon name="chevrons-up-down" class="ms-auto" />
                </.sidebar_menu_button>
              </.dropdown_menu_trigger>
              <.dropdown_menu_content
                side={if sb.mobile, do: "bottom", else: "right"}
                align="start"
                class="min-w-56"
              >
                <.dropdown_menu_label class="text-xs text-muted-foreground">
                  {dgettext("moja_ui", "Teams")}
                </.dropdown_menu_label>
                <.dropdown_menu_item
                  :for={team <- @teams}
                  on_select={@on_team}
                  target={@target}
                  value={team.id}
                >
                  <span class="grid size-6 place-items-center rounded-sm border">
                    <.icon name={team[:icon] || "building-2"} class="size-3.5" />
                  </span>
                  {team.name}
                  <.icon :if={team.id == @chosen.id} name="check" class="ms-auto" />
                </.dropdown_menu_item>
                <.dropdown_menu_separator :if={@team_actions != []} />
                {render_slot(@team_actions)}
              </.dropdown_menu_content>
            </.dropdown_menu>
          </.sidebar_menu_item>
        </.sidebar_menu>
      </:head>
      <:nav :let={sb}>
        <.nav_skeleton :if={@loading} />
        <.sidebar_group :if={!@loading}>
          <.sidebar_group_label :if={@items_title}>{@items_title}</.sidebar_group_label>
          <.sub_nav id={@id} items={@items} current={@current} sb={sb} rail />
        </.sidebar_group>
        <.sidebar_group
          :if={@projects && !@loading}
          class="group-data-[collapsible=icon]:hidden"
        >
          <.sidebar_group_label>
            {@projects_title || dgettext("moja_ui", "Projects")}
          </.sidebar_group_label>
          <p :if={@projects == []} class="px-2 text-sm text-muted-foreground">
            {dgettext("moja_ui", "Nothing yet")}
          </p>
          <.sidebar_menu>
            <.sidebar_menu_item :for={project <- @projects}>
              <.sidebar_menu_button
                id={"#{@id}-project-#{project.id}" <> sb.suffix}
                navigate={project[:navigate]}
                patch={project[:patch]}
                href={project[:href]}
                current={project.id == @current}
                class={["max-md:h-10", @project_menu != [] && "pe-8"]}
              >
                <.icon name={project[:icon] || "folder"} />
                <span>{project.label}</span>
              </.sidebar_menu_button>
              <.dropdown_menu
                :if={@project_menu != []}
                id={"#{@id}-project-#{project.id}-menu" <> sb.suffix}
                class="absolute end-1 top-1.5 max-md:top-2.5"
              >
                <.dropdown_menu_trigger>
                  <.sidebar_menu_action
                    label={dgettext("moja_ui", "More for %{name}", name: project.label)}
                    show_on_hover
                    class="static"
                  >
                    <.icon name="ellipsis" />
                  </.sidebar_menu_action>
                </.dropdown_menu_trigger>
                <.dropdown_menu_content
                  side={if sb.mobile, do: "bottom", else: "right"}
                  align="start"
                  class="min-w-48"
                >
                  {render_slot(@project_menu, project)}
                </.dropdown_menu_content>
              </.dropdown_menu>
            </.sidebar_menu_item>
          </.sidebar_menu>
        </.sidebar_group>
      </:nav>
      {render_slot(@inner_block)}
    </.sidebar_layout>
    """
  end
end
