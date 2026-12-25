defmodule MojaUIDocsWeb.ShowcaseLive do
  @moduledoc """
  Whole pages made of the registry's components, at `/examples/dashboard`,
  `/examples/tasks`, `/examples/sign-in` and `/examples/chat`. Each is a live component with its
  own state; nothing is saved. The chat's answers come from a process of their own.
  """
  use Phoenix.LiveView
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUIDocsWeb.PageComponents

  alias MojaUIDocsWeb.{Layouts, ShowcaseChat, ShowcaseDashboard, ShowcaseSignIn, ShowcaseTasks}

  @pages %{
    "dashboard" => ShowcaseDashboard,
    "tasks" => ShowcaseTasks,
    "sign-in" => ShowcaseSignIn,
    "chat" => ShowcaseChat
  }

  @impl true
  def mount(_params, _session, socket), do: {:ok, socket}

  @impl true
  def handle_params(%{"page" => page} = params, _uri, socket) do
    module =
      @pages[page] || raise(MojaUIDocs.NotFoundError, "no example page #{inspect(page)}")

    {_, title, _} = List.keyfind(pages(), page, 0)

    {:noreply,
     assign(socket,
       page: page,
       module: module,
       view: params["view"],
       params: params,
       page_title: title
     )}
  end

  # A word of the pretend assistant: its component cannot be sent to directly.
  @impl true
  def handle_info({:chat, chat}, socket) do
    if socket.assigns.page == "chat",
      do: send_update(ShowcaseChat, id: "page-chat", chat: chat)

    {:noreply, socket}
  end

  defp pages do
    [
      {"dashboard", dgettext("pages", "Dashboard"), "/examples/dashboard"},
      {"tasks", dgettext("pages", "Tasks"), "/examples/tasks"},
      {"sign-in", dgettext("pages", "Sign in"), "/examples/sign-in"},
      {"chat", dgettext("pages", "Chat"), "/examples/chat"}
    ]
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :pages, pages())

    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path} flash={@flash} sidebar={false}>
      <.hero id="showcase-hero" title={dgettext("pages", "Whole pages, made of these parts")}>
        <p>
          {dgettext("pages", "Try them: they sort, search, count and check as a real app does.")}
        </p>
        <:actions>
          <.button navigate="/blocks">{dgettext("pages", "Browse the blocks")}</.button>
          <.button variant="secondary" navigate="/components">
            {dgettext("pages", "See the components")}
          </.button>
        </:actions>
      </.hero>
      <div class="mx-auto max-w-360 px-4 pb-20 sm:px-6">
        <.page_nav
          id="showcase-nav"
          label={dgettext("pages", "Example pages")}
          current={@page}
          items={@pages}
        />
        <div id={"showcase-" <> @page} class="mt-4">
          <.live_component module={@module} id={"page-" <> @page} view={@view} params={@params} />
        </div>
      </div>
    </Layouts.app>
    """
  end
end
