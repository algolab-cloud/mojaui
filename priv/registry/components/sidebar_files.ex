defmodule MojaUI.Components.SidebarFiles do
  @moduledoc """
  An app's page with a tree of files in the sidebar, and a list of what changed.

  A block. The frame is `sidebar_simple`'s and the files are a `tree` of links,
  so arrows, `Home`, `End` and typing a name move in it. Above it stands a
  short list of changed files, each with what happened to it.

      <.sidebar_files id="editor" files={@files} current={@path} changes={@changes}
        breadcrumb={@crumbs}>
        …the file…
      </.sidebar_files>

  A file is an item of `tree`: `%{value: "lib/shop.ex", label: "shop.ex", patch: …}`, and
  a folder has `children`. `icon` is up to you; without it a folder and a file
  get their own. Without `breadcrumb` the header shows the path to `current`,
  folder by folder.

  A change is `%{value: …, label: …, state: "modified", patch: …}`, with
  `state` one of `modified`, `added` or `deleted`.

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

  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Sidebar
  import MojaUI.Components.SidebarSimple, only: [sidebar_layout: 1, layout: 2]
  import MojaUI.Components.SidebarSubmenus, only: [nav_skeleton: 1]
  import MojaUI.Components.Tree

  @moja_ui_name "sidebar_files"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :files, :list, required: true, doc: "The files and folders, as `items` of `tree`."
  attr :current, :any, default: nil, doc: "The `value` of the file being shown."

  attr :expanded, :list,
    default: nil,
    doc: "The open folders, as `open` of `tree`. Defaults to the folders around `current`."

  attr :on_expand, :any, default: nil, doc: "As `on_open_change` of `tree`."
  attr :on_load, :any, default: nil, doc: "As on `tree`, for folders with `lazy: true`."
  attr :files_title, :string, default: nil, doc: "Defaults to \"Files\"."

  attr :changes, :list,
    default: [],
    doc: "`%{value: …, label: …, state: …}` maps with `navigate`, `patch` or `href`."

  attr :changes_title, :string, default: nil, doc: "Defaults to \"Changes\"."
  attr :loading, :boolean, default: false, doc: "Placeholders in place of the files."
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

  def sidebar_files(assigns) do
    path = path(assigns.files, to_string(assigns.current)) || []

    assigns =
      assign(assigns,
        frame:
          layout(
            Map.put(
              assigns,
              :breadcrumb,
              assigns.breadcrumb || Enum.map(path, &%{label: &1.label})
            ),
            []
          ),
        opened: assigns.expanded || path |> Enum.drop(-1) |> Enum.map(& &1.value),
        nodes: with_icons(assigns.files),
        files_heading: assigns.files_title || dgettext("moja_ui", "Files"),
        changes_heading: assigns.changes_title || dgettext("moja_ui", "Changes")
      )

    ~H"""
    <.sidebar_layout {@frame}>
      <:nav :let={sb}>
        <.sidebar_group :if={@changes != [] && !@loading}>
          <.sidebar_group_label>{@changes_heading}</.sidebar_group_label>
          <.sidebar_menu class="gap-0.5">
            <.sidebar_menu_item :for={change <- @changes}>
              <.sidebar_menu_button
                id={"#{@id}-change-#{key(change.value)}" <> sb.suffix}
                navigate={change[:navigate]}
                patch={change[:patch]}
                href={change[:href]}
                class="max-md:h-10"
              >
                <.icon name="file" class="text-muted-foreground" />
                <span class={["min-w-0 flex-1 truncate", change.state == "deleted" && "line-through"]}>
                  {change.label}
                </span>
                <span class={["ms-auto font-mono text-xs", color(change.state)]}>
                  <span aria-hidden="true">{letter(change.state)}</span>
                  <span class="sr-only">{word(change.state)}</span>
                </span>
              </.sidebar_menu_button>
            </.sidebar_menu_item>
          </.sidebar_menu>
        </.sidebar_group>
        <.nav_skeleton :if={@loading} rows={8} />
        <.sidebar_group :if={!@loading}>
          <.sidebar_group_label>{@files_heading}</.sidebar_group_label>
          <.tree
            id={"#{@id}-files" <> sb.suffix}
            label={@files_heading}
            choice="none"
            items={@nodes}
            value={@current}
            open={@opened}
            on_open_change={@on_expand}
            on_load={@on_load}
            target={@target}
          />
        </.sidebar_group>
      </:nav>
      {render_slot(@inner_block)}
    </.sidebar_layout>
    """
  end

  # The items from the root to the current file.
  defp path(items, current) do
    Enum.find_value(items, fn item ->
      if to_string(item.value) == current do
        [item]
      else
        rest = path(item[:children] || [], current)
        rest && [item | rest]
      end
    end)
  end

  defp with_icons(items) do
    for item <- items do
      folder? = item[:children] != nil or item[:lazy] == true
      item = Map.put_new(item, :icon, if(folder?, do: "folder", else: "file"))
      if item[:children], do: Map.update!(item, :children, &with_icons/1), else: item
    end
  end

  defp key(value), do: value |> to_string() |> Base.url_encode64(padding: false)

  defp letter("modified"), do: "M"
  defp letter("added"), do: "A"
  defp letter("deleted"), do: "D"

  defp word("modified"), do: dgettext("moja_ui", "Modified")
  defp word("added"), do: dgettext("moja_ui", "Added")
  defp word("deleted"), do: dgettext("moja_ui", "Deleted")

  defp color("added"), do: "text-success"
  defp color("deleted"), do: "text-destructive"
  defp color(_modified), do: "text-warning"
end
