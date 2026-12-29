defmodule MojaUIDocsWeb.SearchLive do
  @moduledoc """
  The search dialog (Cmd/Ctrl K): every page, guide, component, block and chart,
  by title, name and description in both languages.

  The root layout renders it beside the page, as a LiveView of its own. Live
  navigation replaces the page and leaves this one, so its list is sent once, after
  the first page has connected, and the typing is answered in the browser.

  The pages last visited are kept in the browser (`localStorage`) and shown
  first while nothing is typed.
  """
  use MojaUIDocsWeb, :live_view
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Command
  import MojaUI.Components.Kbd

  alias MojaUIDocs.Nav

  @recent 5

  @impl true
  def mount(_params, session, socket) do
    locale = session["locale"] || "en"
    MojaUIDocsWeb.Plugs.Locale.put_locale(locale)
    groups = if connected?(socket), do: Nav.search(), else: []

    entries = for {_, _, entries} <- groups, entry <- entries, into: %{}, do: {entry.path, entry}
    {:ok, assign(socket, groups: groups, entries: entries, recent: []), layout: false}
  end

  @impl true
  def handle_event("recent", %{"paths" => paths}, socket) when is_list(paths) do
    recent =
      for path <- Enum.take(paths, 20), entry = socket.assigns.entries[path], do: entry

    {:noreply, assign(socket, :recent, Enum.take(recent, @recent))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id="docs-search-root" phx-hook=".Search">
      <.command_dialog
        id="docs-search"
        shortcut="mod+k"
        label={dgettext("docs", "Search the documentation")}
        description={dgettext("docs", "Type to find a page, then press Enter to open it.")}
        trigger_class="hidden"
        content_class="top-[12svh] translate-y-0 sm:max-w-xl"
      >
        <.command_input
          for="docs-search"
          placeholder={dgettext("docs", "Search documentation…")}
          autofocus
        />
        <.command_empty for="docs-search" class="px-6 py-12">
          <span class="block font-medium">{dgettext("docs", "No page found.")}</span>
          <span class="mt-1 block text-muted-foreground">
            {dgettext("docs", "Try another word, such as the name of a component.")}
          </span>
        </.command_empty>
        <.command_list for="docs-search" class="h-[min(24rem,60svh)] max-h-none">
          <.command_group
            :if={@recent != []}
            for="docs-search"
            key="recent"
            heading={dgettext("docs", "Recent")}
          >
            <.entry
              :for={entry <- @recent}
              entry={entry}
              value={"recent:" <> entry.path}
              icon="rotate-ccw"
            />
          </.command_group>
          <%!-- One group, because the best match of all has to come first and a group keeps its
               place. The kinds' headings stand over their first entry until something is typed. --%>
          <.command_group
            :if={@groups != []}
            for="docs-search"
            key="all"
            aria-label={dgettext("docs", "Pages")}
          >
            <.entry
              :for={{{id, heading, entry}, place} <- Enum.with_index(flat(@groups))}
              entry={entry}
              value={entry.path}
              icon={icon_of(id)}
              heading={heading}
              place={place}
            />
          </.command_group>
        </.command_list>
        <div class="flex items-center gap-4 border-t bg-muted/50 px-4 py-2.5 text-xs text-muted-foreground max-sm:hidden">
          <span class="inline-flex items-center gap-1.5">
            <.kbd class="border bg-background">↵</.kbd>
            {dgettext("docs", "Open the page")}
          </span>
          <span class="inline-flex items-center gap-1.5">
            <.kbd class="border bg-background">↑</.kbd>
            <.kbd class="border bg-background">↓</.kbd>
            {dgettext("docs", "Move")}
          </span>
        </div>
      </.command_dialog>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Search">
      const KEY = "moja-docs:recent";
      const fold = (text) =>
        text.toLowerCase().normalize("NFD").replace(/\p{Diacritic}/gu, "");
      const read = () => {
        try {
          const list = JSON.parse(localStorage.getItem(KEY));
          return Array.isArray(list) ? list.filter((p) => typeof p === "string") : [];
        } catch (_) {
          return [];
        }
      };

      // Every word typed must begin a word of the entry. The title counts most,
      // then the name and the description. A title that only holds the letters
      // in order comes last, so a slip of the finger still finds its page.
      const score = (item, query) => {
        const words = fold(query).split(/\s+/).filter(Boolean);
        if (!words.length) return 1;
        if (String(item.value).startsWith("recent:")) return 0;
        const title = fold(item.label ?? "");
        const rest = fold((item.keywords ?? []).join(" ")).replace(/_/g, " ");
        const typed = words.join(" ");
        if (title === typed || title.replaceAll(" ", "") === typed) return 1;
        if (title.startsWith(typed)) return 0.95;
        const starts = (text, word) => ` ${text}`.replace(/[^\p{L}\p{N}]+/gu, " ").includes(` ${word}`);
        if (words.every((word) => starts(title, word))) return 0.85;
        if (title.includes(typed)) return 0.75;
        if (words.every((word) => starts(title, word) || starts(rest, word))) return 0.5;
        if (typed.length < 3) return 0;
        let at = -1;
        for (const letter of typed.replaceAll(" ", ""))
          if ((at = title.indexOf(letter, at + 1)) === -1) return 0;
        return title[0] === typed[0] ? 0.1 : 0;
      };

      export default {
        mounted() {
          const command = document.getElementById("docs-search-command");
          customElements.whenDefined(command.localName).then(() => (command.filter = score));
          // The command leaves out what does not match and keeps the rest where it stands, so the
          // best goes to the top here, before the command reads the words.
          this.onInput = ({ target }) => {
            if (target.id === "docs-search-command-input") this.sort(target.value);
          };
          // Firefox ends a composition (an input method, some phone keyboards) before its `input`
          // event, and the command reads the words then.
          for (const type of ["input", "compositionend"])
            this.el.addEventListener(type, this.onInput, true);
          this.onNavigate = () => this.visit();
          window.addEventListener("phx:navigate", this.onNavigate);
          this.onLeave = ({ detail }) => {
            if (detail?.kind !== "redirect") return;
            document
              .getElementById("docs-search")
              .dispatchEvent(new CustomEvent("moja:close", { bubbles: true }));
            this.clear();
          };
          window.addEventListener("phx:page-loading-start", this.onLeave);
          // Safari gives a clicked button no focus, and the dialog gives the focus
          // back to what had it when it opened.
          this.onOpen = ({ target }) => {
            if (target.id === "docs-search" && document.activeElement === document.body)
              document.getElementById("search-button")?.focus({ preventScroll: true });
          };
          window.addEventListener("moja:open", this.onOpen, true);
          this.onClose = ({ target, detail }) => {
            if (target.id === "docs-search" && !detail?.open) this.clear();
          };
          this.el.addEventListener("moja:open-change", this.onClose);
          this.visit();
        },
        destroyed() {
          for (const type of ["input", "compositionend"])
            this.el.removeEventListener(type, this.onInput, true);
          window.removeEventListener("moja:open", this.onOpen, true);
          window.removeEventListener("phx:navigate", this.onNavigate);
          window.removeEventListener("phx:page-loading-start", this.onLeave);
        },
        reconnected() {
          this.visit();
        },
        sort(query) {
          // Each link stands in the element that carries its words.
          const place = new Map();
          for (const link of this.el.querySelectorAll("[data-place]"))
            place.set(link.closest("ui-command-item"), Number(link.dataset.place));
          const points = new Map();
          for (const el of place.keys())
            points.set(
              el,
              score(
                {
                  value: el.getAttribute("value"),
                  label: el.getAttribute("label"),
                  keywords: (el.getAttribute("keywords") ?? "").split(","),
                },
                query,
              ),
            );
          const now = [...place.keys()];
          const best = [...now].sort((a, b) => points.get(b) - points.get(a) || place.get(a) - place.get(b));
          if (best.some((el, i) => el !== now[i])) best[0].parentElement.append(...best);
        },
        // The next search starts empty, with the recent pages on top.
        clear() {
          const input = document.getElementById("docs-search-command-input");
          if (!input?.value) return;
          input.value = "";
          input.dispatchEvent(new InputEvent("input", { bubbles: true }));
        },
        visit() {
          // The static site has other addresses for the same pages.
          const here = window.mojaPath?.() ?? location.pathname;
          const paths = read().filter((path) => path !== here);
          this.pushEvent("recent", { paths });
          if (here === "/") return;
          try {
            localStorage.setItem(KEY, JSON.stringify([here, ...paths].slice(0, 12)));
          } catch (_) {}
        },
      };
    </script>
    """
  end

  attr :entry, :map, required: true
  attr :value, :string, required: true
  attr :icon, :string, required: true
  attr :heading, :string, default: nil
  attr :place, :integer, default: nil

  # The title alone: UI SDK marks what matched in it, and holds text only.
  defp entry(assigns) do
    ~H"""
    <.command_item
      for="docs-search"
      value={@value}
      label={@entry.title}
      keywords={keywords(@entry.keywords)}
      navigate={@entry.path}
      icon={@icon}
      data-heading={@heading}
      data-place={@place}
      class="docs-kind py-2! font-medium [&_svg]:size-4!"
    >
      {@entry.title}
    </.command_item>
    """
  end

  # Every entry with its kind; the first of a kind has the heading.
  defp flat(groups) do
    for {id, title, entries} <- groups,
        {entry, i} <- Enum.with_index(entries),
        do: {id, if(i == 0, do: title), entry}
  end

  defp icon_of("guides"), do: "file-text"
  defp icon_of("blocks"), do: "layout-dashboard"
  defp icon_of("components"), do: "circle"
  defp icon_of(_pages), do: "arrow-right"

  # The list is split on commas; the filter joins it again.
  defp keywords(texts), do: texts |> Enum.join(" ") |> String.replace(~r/[,`*\s]+/, " ")
end
