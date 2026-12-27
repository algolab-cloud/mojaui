defmodule MojaUIDocsWeb.BlocksLive do
  @moduledoc """
  The blocks gallery: `/blocks` (a choice of them) and `/blocks/:group`
  (`sidebar`, `sign-in`, `sign-up`, `dashboard`, `app`). Each block is a
  `MojaUIDocsWeb.BlockFrame`. The groups come from the names in the registry, so
  a new `sidebar_…` block shows up by itself.
  """
  use Phoenix.LiveView
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUIDocsWeb.PageComponents

  alias MojaUIDocs.Registry
  alias MojaUIDocsWeb.Layouts

  @featured ~w(dashboard_full sidebar_teams sign_in_card app_inbox sidebar_raised sign_up_card app_settings)
  @prefixes %{
    "sidebar" => "sidebar_",
    "sign-in" => "sign_in_",
    "sign-up" => "sign_up_",
    "dashboard" => "dashboard_",
    "app" => "app_"
  }

  @impl true
  def mount(_params, _session, socket), do: {:ok, socket}

  @impl true
  def handle_params(params, _uri, socket) do
    group = params["group"] || "featured"

    if group != "featured" and not is_map_key(@prefixes, group) do
      raise MojaUIDocs.NotFoundError, "no blocks #{inspect(group)}"
    end

    {:noreply,
     assign(socket,
       group: group,
       blocks: blocks(group),
       page_title: page_title(group)
     )}
  end

  defp page_title("featured"), do: dgettext("pages", "Blocks")

  defp page_title(group) do
    {_, text, _} = List.keyfind(groups(), group, 0)
    dgettext("pages", "Blocks: %{group}", group: text)
  end

  defp blocks("featured") do
    for name <- @featured, entry = Registry.get(name), do: entry
  end

  defp blocks(group) do
    prefix = Map.fetch!(@prefixes, group)

    Enum.filter(
      Registry.components(),
      &(&1["block"] && String.starts_with?(&1["name"], prefix))
    )
  end

  defp groups do
    [
      {"featured", dgettext("pages", "Featured"), "/blocks"},
      {"sidebar", dgettext("pages", "Sidebar"), "/blocks/sidebar"},
      {"sign-in", dgettext("pages", "Sign in"), "/blocks/sign-in"},
      {"sign-up", dgettext("pages", "Sign up"), "/blocks/sign-up"},
      {"dashboard", dgettext("pages", "Dashboard"), "/blocks/dashboard"},
      {"app", dgettext("pages", "App pages"), "/blocks/app"}
    ]
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :groups, groups())

    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path} flash={@flash} sidebar={false}>
      <.hero id="blocks-hero" title={dgettext("pages", "Whole screens, ready to change")}>
        <:note><.announcement /></:note>
        <p>
          {dgettext(
            "pages",
            "Sidebars, sign-in pages, dashboards and app pages, built from the components. Add one to your app, then change the code as you like."
          )}
        </p>
        <:actions>
          <.button href="#blocks">{dgettext("pages", "Browse the blocks")}</.button>
          <.button variant="secondary" navigate="/components">
            {dgettext("pages", "See the components")}
          </.button>
        </:actions>
      </.hero>

      <div id="blocks" class="mx-auto max-w-360 scroll-mt-20 px-4 pb-20 sm:px-6">
        <.page_nav
          id="blocks-nav"
          label={dgettext("pages", "Kinds of blocks")}
          current={@group}
          items={@groups}
        >
          <:actions>
            <.button variant="secondary" size="sm" navigate="/components#all-blocks">
              {dgettext("pages", "Browse all blocks")}
            </.button>
          </:actions>
        </.page_nav>
        <div id={"blocks-" <> @group} class="mt-6 flex flex-col gap-16 md:gap-20">
          <.live_component
            :for={entry <- @blocks}
            module={MojaUIDocsWeb.BlockFrame}
            id={"block-" <> entry["name"]}
            entry={entry}
            locale={@locale}
          />
        </div>
      </div>
    </Layouts.app>
    """
  end
end
