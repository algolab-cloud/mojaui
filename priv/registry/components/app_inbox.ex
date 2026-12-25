defmodule MojaUI.Components.AppInbox do
  @moduledoc """
  An inbox: folders, a list of messages, and the open one beside it to read and answer.

  A block. It follows the width it is given: from 64rem the folders stand at the
  side, from 48rem the list and the message share the page, and below that
  one shows at a time, with a button back to the list.

      <.app_inbox id="inbox" folders={@folders} folder={@folder} messages={@messages}
        message={@message} back="/inbox" search={@q} on_search="search">
        <:body :let={m}>{m.text}</:body>
        <:actions :let={m}><.button …>Archive</.button></:actions>
        <:reply :let={m}>…a form…</:reply>
      </.app_inbox>

  A folder is `%{id: …, label: …, icon: …}` with an optional `count`. A message is
  `%{id: …, from: …, subject: …, time: …}`, with an optional `preview`, `email`,
  `unread` and `tags` (a list of words). Both take `navigate`, `patch` or
  `href`, so each has an address and the browser's back button works.

  Give the block a height: the list and the message each scroll in their own
  place.

  ## Keyboard

  Pattern: none

  No keys of its own. `Tab` moves through the folders, the search, the messages
  and the open one; `Enter` opens a message.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Avatar
  import MojaUI.Components.Badge, only: [badge: 1]
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.ListState, only: [list_empty: 1, list_error: 1]
  import MojaUI.Components.Segmented, only: [segmented_tabs: 1]
  import MojaUI.Components.Skeleton, only: [skeleton: 1]

  @moja_ui_name "app_inbox"

  attr :id, :string, required: true, doc: "Part ids are derived from it."
  attr :folders, :list, default: [], doc: "The folders, or none."
  attr :folder, :any, default: nil, doc: "The `id` of the open folder."
  attr :messages, :list, required: true, doc: "The messages of the list, in order."
  attr :message, :map, default: nil, doc: "The open message, as one of `messages`."

  attr :back, :string,
    default: nil,
    doc: "The list's path, patched by the button back to it where only one shows."

  attr :search, :string, default: nil, doc: "What is typed in the search. `nil` draws no search."
  attr :on_search, :any, default: nil, doc: "The search's `phx-change`. Sends `q`."
  attr :unread, :boolean, default: false, doc: "Whether only the unread messages show."

  attr :on_unread, :any,
    default: nil,
    doc: "Shows the choice \"All\" or \"Unread\". Sends `value`: `all` or `unread`."

  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :loading, :boolean, default: false, doc: "Placeholders in place of the list."
  attr :error, :any, default: nil, doc: "A message in place of the list, or `true`."
  attr :on_retry, :any, default: nil, doc: "Shows \"Try again\" beside `error`."
  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :folders_top, doc: "Over the folders, such as a button to write."
  slot :body, required: true, doc: "The open message's text. `:let` gives the message."
  slot :actions, doc: "Buttons over the open message. `:let` gives it."
  slot :reply, doc: "Under the open message, such as a form. `:let` gives it."

  def app_inbox(assigns) do
    assigns =
      assign(
        assigns,
        :heading,
        Enum.find_value(
          assigns.folders,
          dgettext("moja_ui", "Messages"),
          &(&1.id == assigns.folder && &1.label)
        )
      )

    ~H"""
    <div
      id={@id}
      data-slot="app-inbox"
      class={cn(["@container h-svh w-full bg-background text-foreground", @class])}
      {@rest}
    >
      <div class="flex h-full min-h-0 flex-col @5xl:flex-row">
        <div
          :if={@folders != [] || @folders_top != []}
          class={[
            "flex shrink-0 items-center gap-2 border-b p-2 @5xl:w-52 @5xl:flex-col @5xl:items-stretch @5xl:gap-4 @5xl:border-e @5xl:border-b-0 @5xl:p-3",
            @message && "@max-3xl:hidden"
          ]}
        >
          <div :if={@folders_top != []} class="shrink-0 @max-5xl:order-last">
            {render_slot(@folders_top)}
          </div>
          <nav
            aria-label={dgettext("moja_ui", "Folders")}
            class="min-w-0 flex-1 overflow-x-auto p-0.5 @5xl:overflow-visible"
          >
            <ul class="flex w-max gap-1 @5xl:w-full @5xl:flex-col">
              <li :for={folder <- @folders}>
                <.link
                  id={"#{@id}-folder-#{folder.id}"}
                  {to(folder)}
                  aria-current={folder.id == @folder && "page"}
                  class={[
                    "flex h-10 items-center gap-2 rounded-md px-3 text-sm whitespace-nowrap outline-none @5xl:h-8 @5xl:px-2",
                    "focus-visible:ring-2 focus-visible:ring-ring",
                    if(folder.id == @folder,
                      do: "bg-accent font-medium text-accent-foreground",
                      else: "text-muted-foreground hover:bg-accent hover:text-accent-foreground"
                    )
                  ]}
                >
                  <.icon :if={folder[:icon]} name={folder.icon} />{folder.label}
                  <span :if={folder[:count]} class="ms-auto text-xs tabular-nums">
                    {folder.count}
                  </span>
                </.link>
              </li>
            </ul>
          </nav>
        </div>

        <div class="flex min-h-0 min-w-0 flex-1">
          <section
            aria-labelledby={"#{@id}-list-title"}
            aria-busy={@loading && "true"}
            class={[
              "flex min-h-0 w-full shrink-0 flex-col @3xl:w-80 @3xl:border-e",
              @message && "@max-3xl:hidden"
            ]}
          >
            <div class="grid shrink-0 gap-3 border-b p-4">
              <div class="flex min-h-8 items-center justify-between gap-2">
                <h1 id={"#{@id}-list-title"} class="truncate font-semibold">{@heading}</h1>
                <.segmented_tabs
                  :if={@on_unread}
                  id={"#{@id}-unread"}
                  label={dgettext("moja_ui", "Which messages")}
                  items={[
                    %{value: "all", label: dgettext("moja_ui", "All")},
                    %{value: "unread", label: dgettext("moja_ui", "Unread")}
                  ]}
                  value={if @unread, do: "unread", else: "all"}
                  on_change={@on_unread}
                  target={@target}
                />
              </div>
              <form
                :if={@search != nil}
                id={"#{@id}-search"}
                role="search"
                phx-change={@on_search}
                phx-submit={@on_search}
                phx-target={@target}
                class="relative"
              >
                <.icon
                  name="search"
                  class="pointer-events-none absolute start-2.5 top-1/2 -translate-y-1/2 text-muted-foreground"
                />
                <.input
                  id={"#{@id}-search-q"}
                  type="search"
                  name="q"
                  value={@search}
                  autocomplete="off"
                  aria-label={dgettext("moja_ui", "Search")}
                  placeholder={dgettext("moja_ui", "Search")}
                  phx-debounce="150"
                  class="ps-8 max-sm:h-10"
                />
              </form>
            </div>
            <div
              class="min-h-0 flex-1 overflow-y-auto"
              tabindex="0"
              role="group"
              aria-labelledby={"#{@id}-list-title"}
            >
              <%= cond do %>
                <% @loading -> %>
                  <p role="status" class="sr-only">{dgettext("moja_ui", "Loading")}</p>
                  <div :for={_ <- 1..6} class="grid gap-2 border-b p-4">
                    <.skeleton class="h-4 w-32" />
                    <.skeleton class="h-4 w-48" />
                    <.skeleton class="h-4 w-full" />
                  </div>
                <% @error -> %>
                  <.list_error
                    message={if is_binary(@error), do: @error}
                    on_retry={@on_retry}
                    target={@target}
                  />
                <% @messages == [] && (@unread || @search not in [nil, ""]) -> %>
                  <.list_empty icon="search" title={dgettext("moja_ui", "No message fits")} />
                <% @messages == [] -> %>
                  <.list_empty icon="inbox" title={dgettext("moja_ui", "No messages")} />
                <% true -> %>
                  <ul class="divide-y">
                    <li :for={m <- @messages}>
                      <.link
                        id={"#{@id}-message-#{m.id}"}
                        {to(m)}
                        aria-current={@message && @message.id == m.id && "true"}
                        class={[
                          "grid gap-1 p-4 text-sm outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset",
                          if(@message && @message.id == m.id,
                            do: "bg-accent text-accent-foreground",
                            else: "hover:bg-accent/50"
                          )
                        ]}
                      >
                        <span class="flex items-center gap-2">
                          <span :if={m[:unread]} class="size-2 shrink-0 rounded-full bg-primary">
                            <span class="sr-only">{dgettext("moja_ui", "Unread")}</span>
                          </span>
                          <span class={["min-w-0 flex-1 truncate", m[:unread] && "font-semibold"]}>
                            {m.from}
                          </span>
                          <span class="shrink-0 text-xs text-muted-foreground tabular-nums">
                            {m.time}
                          </span>
                        </span>
                        <span class={["truncate", m[:unread] && "font-medium"]}>{m.subject}</span>
                        <span :if={m[:preview]} class="line-clamp-2 text-muted-foreground">
                          {m.preview}
                        </span>
                        <span :if={m[:tags] not in [nil, []]} class="mt-1 flex flex-wrap gap-1">
                          <.badge :for={tag <- m.tags} variant="outline">{tag}</.badge>
                        </span>
                      </.link>
                    </li>
                  </ul>
              <% end %>
            </div>
          </section>

          <article
            :if={@message}
            id={"#{@id}-open"}
            aria-labelledby={"#{@id}-subject"}
            class="flex min-h-0 min-w-0 flex-1 flex-col"
          >
            <div class="flex min-h-14 shrink-0 items-center gap-2 border-b px-4 py-2">
              <.button
                :if={@back}
                id={"#{@id}-back"}
                patch={@back}
                variant="ghost"
                size="sm"
                phx-mounted={JS.focus()}
                class="-ms-2 max-sm:h-10 @3xl:hidden"
              >
                <.icon name="arrow-left" class="rtl:-scale-x-100" />{@heading}
              </.button>
              <div :if={@actions != []} class="ms-auto flex items-center gap-1 @3xl:ms-0">
                {render_slot(@actions, @message)}
              </div>
            </div>
            <div
              id={"#{@id}-text-#{@message.id}"}
              tabindex="0"
              role="group"
              aria-labelledby={"#{@id}-subject"}
              class="min-h-0 flex-1 overflow-y-auto"
            >
              <header class="flex items-start gap-3 px-4 pt-6 md:px-6">
                <.avatar class="size-10" aria-hidden="true">
                  <.avatar_fallback>{initials(@message.from)}</.avatar_fallback>
                </.avatar>
                <div class="grid min-w-0 flex-1 gap-0.5 text-sm">
                  <h2 id={"#{@id}-subject"} class="text-base font-semibold text-balance">
                    {@message.subject}
                  </h2>
                  <p class="truncate">
                    {@message.from}
                    <span :if={@message[:email]} class="text-muted-foreground">{@message.email}</span>
                  </p>
                </div>
                <span class="shrink-0 text-xs text-muted-foreground tabular-nums">
                  {@message.time}
                </span>
              </header>
              <div class="max-w-prose space-y-4 px-4 py-6 text-sm leading-relaxed md:px-6">
                {render_slot(@body, @message)}
              </div>
            </div>
            <div :if={@reply != []} class="shrink-0 border-t p-4">
              {render_slot(@reply, @message)}
            </div>
          </article>
          <div
            :if={!@message}
            class="hidden min-w-0 flex-1 place-content-center justify-items-center gap-2 p-6 text-center text-sm text-muted-foreground @3xl:grid"
          >
            <.icon name="mail" class="size-6" />
            <p>{dgettext("moja_ui", "Choose a message to read it here.")}</p>
          </div>
        </div>
      </div>
    </div>
    """
  end

  defp to(item), do: for(k <- [:navigate, :patch, :href], v = item[k], do: {k, v})

  defp initials(name) do
    name |> String.split() |> Enum.take(2) |> Enum.map_join(&String.first/1) |> String.upcase()
  end
end
