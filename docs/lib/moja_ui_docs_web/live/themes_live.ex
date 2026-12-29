defmodule MojaUIDocsWeb.ThemesLive do
  @moduledoc """
  The theme builder, `/themes` and `/themes/:preset`.

  The preset code in the address is the theme: a link shares it, a reload and a reconnect
  keep it, and the language switch does too. `scene`, `view` and `lock` in the query say
  what is shown. Undo and redo are kept by the server and, against a lost connection, in
  the tab's session storage (the hook below).

  The preview is one or two frames of `MojaUIDocsWeb.ThemePreviewLive`, real pages with
  their own width, so `md:` and an open menu behave as in an app. A change of theme is
  written into them as a style sheet; they do not load again.
  """
  use MojaUIDocsWeb, :live_view
  use Gettext, backend: MojaUIDocs.Gettext

  # The site is built with the registry's parts, not with the generated ones.
  import MojaUIDocsWeb.CoreComponents, only: []
  import MojaUIDocsWeb.DocComponents, only: [source: 1]
  import MojaUI.Components.{Button, Dialog, Drawer, Kbd, Popover, Segmented, Tabs}
  import MojaUIDocsWeb.ThemeIcons

  alias MojaUI.Theme
  alias MojaUI.Theme.{Catalog, Color, Contrast}
  alias MojaUIDocs.ThemeBuilder
  alias MojaUIDocsWeb.Plugs.SiteTheme
  alias MojaUIDocsWeb.ThemePreviewLive

  @fields Theme.fields()
  @field_names Map.new(@fields, &{Atom.to_string(&1), &1})
  @modes %{"light" => :light, "dark" => :dark}
  # `site` follows the site: light or dark as the page around the preview is.
  @views ~w(site light dark both)
  @panels ~w(choices colours checks)
  @history 60

  @impl true
  def mount(_params, session, socket) do
    {:ok,
     socket
     |> assign(:page_title, dgettext("docs", "Theme builder"))
     |> assign(:site_theme, session["site_theme"])
     |> assign(:past, [])
     |> assign(:future, [])
     |> assign(:panel, "choices")
     |> assign(:colour_mode, :light)
     |> assign(:site_mode, "light")
     |> assign(:rejected, %{})
     |> assign(:dialog, nil)
     |> assign(:open_error, nil)
     |> assign(:theme, nil)}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    {theme, unread} =
      case params["preset"] && Theme.decode(params["preset"]) do
        nil -> {%Theme{}, nil}
        {:ok, theme} -> {theme, nil}
        {:error, reason} -> {%Theme{}, reason}
      end

    {:noreply,
     socket
     |> assign(:unread, unread)
     |> assign(:scene, one_of(params["scene"], ThemePreviewLive.scenes()))
     |> assign(:view, one_of(params["view"], @views))
     |> assign(:locks, locks(params["lock"]))
     |> show(theme)}
  end

  defp one_of(value, allowed), do: if(value in allowed, do: value, else: hd(allowed))

  defp locks(text) when is_binary(text) do
    names = String.split(text, ",")

    Enum.filter(@fields, &(Atom.to_string(&1) in names)) ++
      if("own" in names, do: [:own], else: [])
  end

  defp locks(_), do: []

  # What follows from the theme, worked out only when it changed.
  defp show(%{assigns: %{theme: theme}} = socket, theme), do: socket

  defp show(socket, theme) do
    pairs = Contrast.pairs(theme)

    failures =
      for pair <- pairs, not pair.pass?, do: Map.put(pair, :offer, Contrast.suggest(theme, pair))

    assign(socket,
      theme: theme,
      code: Theme.encode(theme),
      css: SiteTheme.style(theme),
      pairs: pairs,
      failures: failures,
      colours: %{light: Theme.colours_of(theme, :light), dark: Theme.colours_of(theme, :dark)}
    )
  end

  ## Events

  # Every change of the theme goes through here, so every one can be undone.
  defp change(socket, theme) do
    if theme == socket.assigns.theme do
      socket
    else
      socket
      |> assign(:past, Enum.take([socket.assigns.code | socket.assigns.past], @history))
      |> assign(:future, [])
      |> go(theme)
    end
  end

  defp go(socket, theme, query \\ []) do
    push_patch(socket, to: address(socket.assigns, Theme.encode(theme), query), replace: true)
  end

  defp address(assigns, code, changed) do
    query =
      [scene: assigns.scene, view: assigns.view, lock: Enum.join(assigns.locks, ",")]
      |> Keyword.merge(changed)
      |> Enum.reject(fn {key, value} -> value == default(key) end)

    base = if code == Theme.encode(%Theme{}), do: "/themes", else: "/themes/" <> code
    if query == [], do: base, else: base <> "?" <> URI.encode_query(query)
  end

  defp default(:scene), do: hd(ThemePreviewLive.scenes())
  defp default(:view), do: hd(@views)
  defp default(:lock), do: ""

  @impl true
  # Each field is a form of its own, so one name is among the parameters.
  def handle_event("choose", params, socket) do
    with {name, value} <- Enum.find(params, fn {name, _} -> @field_names[name] end),
         {:ok, theme} <- Theme.put(socket.assigns.theme, @field_names[name], value) do
      {:noreply, change(socket, theme)}
    else
      _ -> {:noreply, socket}
    end
  end

  def handle_event("lock", %{"field" => name}, socket) do
    locks = socket.assigns.locks

    case if(name == "own", do: :own, else: @field_names[name]) do
      nil ->
        {:noreply, socket}

      field ->
        locks = if field in locks, do: List.delete(locks, field), else: locks ++ [field]
        {:noreply, go(socket, socket.assigns.theme, lock: Enum.join(locks, ","))}
    end
  end

  def handle_event("scene", %{"value" => scene}, socket),
    do: {:noreply, go(socket, socket.assigns.theme, scene: scene)}

  def handle_event("view", %{"value" => view}, socket),
    do: {:noreply, go(socket, socket.assigns.theme, view: view)}

  def handle_event("flip", _params, socket) do
    view = if seen(socket.assigns) == "dark", do: "light", else: "dark"
    {:noreply, go(socket, socket.assigns.theme, view: view)}
  end

  # Only the browser knows whether the site is light or dark.
  def handle_event("site-mode", %{"mode" => mode}, socket) when is_map_key(@modes, mode),
    do: {:noreply, assign(socket, :site_mode, mode)}

  def handle_event("panel", %{"value" => panel}, socket) when panel in @panels,
    do: {:noreply, assign(socket, :panel, panel)}

  def handle_event("colour-mode", %{"value" => mode}, socket) when is_map_key(@modes, mode),
    do: {:noreply, assign(socket, colour_mode: @modes[mode], rejected: %{})}

  def handle_event("colour", %{"_target" => [kind, token]} = params, socket) do
    text = params[kind][token]
    mode = socket.assigns.colour_mode

    case token in Theme.colour_tokens() && Theme.put_own(socket.assigns.theme, mode, token, text) do
      {:ok, theme} ->
        {:noreply, socket |> update(:rejected, &Map.delete(&1, token)) |> change(theme)}

      :error ->
        {:noreply, update(socket, :rejected, &Map.put(&1, token, text))}

      false ->
        {:noreply, socket}
    end
  end

  def handle_event("drop-colour", %{"token" => token, "mode" => mode}, socket)
      when is_map_key(@modes, mode) do
    {:noreply,
     socket
     |> update(:rejected, &Map.delete(&1, token))
     |> change(Theme.drop_own(socket.assigns.theme, @modes[mode], token))}
  end

  def handle_event("mend", %{"token" => token, "mode" => mode, "colour" => hex}, socket)
      when is_map_key(@modes, mode) do
    case token in Theme.colour_tokens() &&
           Theme.put_own(socket.assigns.theme, @modes[mode], token, hex) do
      {:ok, theme} -> {:noreply, change(socket, theme)}
      _ -> {:noreply, socket}
    end
  end

  def handle_event("shuffle", _params, socket),
    do: {:noreply, change(socket, Theme.shuffle(socket.assigns.theme, socket.assigns.locks))}

  def handle_event("reset", _params, socket), do: {:noreply, change(socket, %Theme{})}

  def handle_event("undo", _params, socket), do: {:noreply, step(socket, :past, :future)}
  def handle_event("redo", _params, socket), do: {:noreply, step(socket, :future, :past)}

  # After a lost connection or a reload the tab still knows the steps.
  def handle_event("restore", %{"code" => code, "past" => past, "future" => future}, socket) do
    if code == socket.assigns.code and socket.assigns.past == [] and socket.assigns.future == [] do
      {:noreply, assign(socket, past: codes(past), future: codes(future))}
    else
      {:noreply, socket}
    end
  end

  def handle_event("dialog", %{"name" => name}, socket) when name in ~w(code open),
    do: {:noreply, assign(socket, dialog: name, open_error: nil)}

  def handle_event("dialog", %{"open" => false}, socket),
    do: {:noreply, assign(socket, :dialog, nil)}

  def handle_event("dialog", _params, socket), do: {:noreply, socket}

  def handle_event("open-preset", %{"code" => text}, socket) do
    # A whole link is fine too: the code is the last part of its path.
    code =
      text
      |> String.trim()
      |> String.split(["?", "#"])
      |> hd()
      |> String.split("/")
      |> List.last()

    case Theme.decode(code) do
      {:ok, theme} -> {:noreply, socket |> assign(:dialog, nil) |> change(theme)}
      {:error, reason} -> {:noreply, assign(socket, :open_error, unread(reason))}
    end
  end

  defp codes(list) when is_list(list),
    do: list |> Enum.take(@history) |> Enum.filter(&match?({:ok, _}, Theme.decode(&1)))

  defp codes(_), do: []

  defp step(socket, from, to) do
    case socket.assigns[from] do
      [] ->
        socket

      [code | rest] ->
        {:ok, theme} = Theme.decode(code)

        socket
        |> assign(from, rest)
        |> assign(to, [socket.assigns.code | socket.assigns[to]])
        |> go(theme)
    end
  end

  defp unread(:version),
    do: dgettext("docs", "This code is from a newer version of mojaui than this site.")

  defp unread(:invalid),
    do: dgettext("docs", "This is not a preset code. Copy it again, whole.")

  ## Page

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app
      locale={@locale}
      current_path={if @code == Theme.encode(%Theme{}), do: "/themes", else: "/themes/" <> @code}
      flash={@flash}
      sidebar={false}
      footer={false}
    >
      <div
        id="theme-builder"
        phx-hook=".ThemeBuilder"
        data-code={@code}
        data-css={@css}
        data-past={Enum.join(@past, " ")}
        data-future={Enum.join(@future, " ")}
        class="flex h-[calc(100svh-(--spacing(14))-1px)] min-h-120 flex-col md:flex-row md:gap-3 md:p-3"
      >
        <h1 class="sr-only">{dgettext("docs", "Theme builder")}</h1>
        <aside
          aria-label={dgettext("docs", "Theme settings")}
          class="hidden w-76 shrink-0 flex-col overflow-hidden rounded-xl border bg-card text-card-foreground md:flex"
        >
          <.panel {panel_assigns(assigns)} id="side" side="right" />
        </aside>

        <section
          aria-label={dgettext("docs", "Preview")}
          class="flex min-h-0 min-w-0 flex-1 flex-col md:gap-3"
        >
          <div class="flex items-center gap-2 overflow-x-auto px-3 py-2 md:p-0">
            <.range_buttons
              label={dgettext("docs", "Scene")}
              items={
                for scene <- ThemePreviewLive.scenes(), do: %{value: scene, label: scene_name(scene)}
              }
              value={@scene}
              on_change="scene"
              class="shrink-0"
            />
            <div
              class="ms-auto flex shrink-0 items-center gap-1"
              role="group"
              aria-label={dgettext("docs", "Shown in")}
            >
              <.button
                :for={{view, icon, name, class} <- views()}
                variant={if seen(assigns) == view, do: "secondary", else: "ghost"}
                size="icon-sm"
                label={name}
                aria-pressed={to_string(seen(assigns) == view)}
                phx-click="view"
                value={view}
                class={class}
              >
                <.glyph name={icon} />
              </.button>
            </div>
          </div>
          <p
            :if={@unread}
            role="alert"
            class="mx-3 rounded-md border border-destructive px-3 py-2 text-sm text-destructive md:mx-0"
          >
            {unread(@unread)} {dgettext("docs", "The standard theme is shown.")}
          </p>
          <div class="flex min-h-0 flex-1 md:gap-3">
            <iframe
              :for={mode <- shown(seen(assigns))}
              id={"preview-#{mode}-#{@scene}"}
              phx-update="ignore"
              title={frame_title(mode)}
              src={frame_address(assigns, mode)}
              data-theme-preview={mode}
              class="size-full min-w-0 flex-1 border-y bg-background md:rounded-xl md:border"
            ></iframe>
          </div>
        </section>

        <div class="flex items-center gap-2 border-t bg-background p-3 md:hidden">
          <%!-- No veil: the preview above is what the person came to see. --%>
          <.drawer id="settings" class="[&_#settings-backdrop]:bg-transparent">
            <.drawer_trigger for="settings" class="flex-1">
              <.glyph name="sliders-horizontal" /> {dgettext("docs", "Change")}
            </.drawer_trigger>
            <.drawer_content for="settings" show_close class="h-[62svh] shadow-lg">
              <.drawer_header class="pb-0 text-start">
                <.drawer_title for="settings">{dgettext("docs", "Theme settings")}</.drawer_title>
              </.drawer_header>
              <div class="flex min-h-0 flex-1 flex-col">
                <.panel {panel_assigns(assigns)} id="sheet" side="bottom" />
              </div>
            </.drawer_content>
          </.drawer>
          <.button
            variant="outline"
            size="icon"
            label={dgettext("docs", "Shuffle")}
            phx-click="shuffle"
          >
            <.glyph name="shuffle" />
          </.button>
          <.button class="flex-1" phx-click="dialog" phx-value-name="code">
            {dgettext("docs", "Get code")}
          </.button>
        </div>
      </div>

      <.code_dialog open={@dialog == "code"} theme={@theme} code={@code} />
      <.open_dialog open={@dialog == "open"} error={@open_error} />
      <.builder_script />
    </Layouts.app>
    """
  end

  defp panel_assigns(assigns) do
    Map.take(
      assigns,
      ~w(theme code locks panel colour_mode colours rejected pairs failures past future site_theme)a
    )
  end

  defp seen(%{view: "site", site_mode: mode}), do: mode
  defp seen(%{view: view}), do: view

  # Without `theme` the frame takes the site's mode by itself, before its first paint.
  defp frame_address(%{scene: scene, code: code, locale: locale, view: view}, mode) do
    theme = if view == "site", do: [], else: [theme: mode]
    "/theme-preview/#{scene}?" <> URI.encode_query([preset: code, locale: locale] ++ theme)
  end

  defp shown("both"), do: ~w(light dark)
  defp shown(view), do: [view]

  defp views do
    [
      {"light", "sun", dgettext("docs", "Light"), nil},
      {"dark", "moon", dgettext("docs", "Dark"), nil},
      {"both", "columns-2", dgettext("docs", "Light and dark"), "max-md:hidden"}
    ]
  end

  defp frame_title("light"), do: dgettext("docs", "Preview, light")
  defp frame_title("dark"), do: dgettext("docs", "Preview, dark")

  defp scene_name("cards"), do: dgettext("docs", "Cards")
  defp scene_name("dashboard"), do: dgettext("docs", "Dashboard")
  defp scene_name("forms"), do: dgettext("docs", "Forms")

  ## The panel, once beside the preview and once in the phone's drawer

  attr :id, :string, required: true
  attr :side, :string, required: true
  attr :theme, :map, required: true
  attr :code, :string, required: true
  attr :locks, :list, required: true
  attr :panel, :string, required: true
  attr :colour_mode, :atom, required: true
  attr :colours, :map, required: true
  attr :rejected, :map, required: true
  attr :pairs, :list, required: true
  attr :failures, :list, required: true
  attr :past, :list, required: true
  attr :future, :list, required: true
  attr :site_theme, :string, default: nil

  defp panel(assigns) do
    ~H"""
    <div class="flex items-center gap-1 p-3 pb-2 max-md:pt-1">
      <.nav_buttons id={@id} panel={@panel} failures={length(@failures)} />
    </div>

    <div id={"#{@id}-body"} class="min-h-0 flex-1 overflow-y-auto overscroll-contain px-3 pb-3">
      <.choices
        :if={@panel == "choices"}
        id={@id}
        side={@side}
        theme={@theme}
        locks={@locks}
        colours={@colours}
      />
      <.own_colours
        :if={@panel == "colours"}
        id={@id}
        theme={@theme}
        mode={@colour_mode}
        colours={@colours[@colour_mode]}
        rejected={@rejected}
        locked={:own in @locks}
      />
      <.checks
        :if={@panel == "checks"}
        id={@id}
        pairs={@pairs}
        failures={@failures}
        colours={@colours}
      />
    </div>

    <div class="space-y-2 border-t p-3">
      <div class="flex items-center gap-1">
        <.button
          id={"#{@id}-copy-code"}
          variant="outline"
          size="sm"
          class="min-w-0 flex-1 justify-between font-mono"
          label={dgettext("docs", "Copy preset code %{code}", code: @code)}
          data-copy={@code}
          data-copied={dgettext("docs", "Copied")}
        >
          <span class="truncate" data-copy-text>{@code}</span><.glyph name="copy" />
        </.button>
        <.button
          :for={{event, icon, name, off} <- steps(@past, @future, @theme)}
          variant="ghost"
          size="icon-sm"
          label={name}
          title={name}
          disabled={off}
          phx-click={event}
        >
          <.glyph name={icon} />
        </.button>
      </div>
      <div class="flex gap-2">
        <.button variant="outline" size="sm" class="flex-1" phx-click="dialog" phx-value-name="open">
          {dgettext("docs", "Open code")}
        </.button>
        <.button variant="outline" size="sm" class="flex-1" phx-click="shuffle">
          <.glyph name="shuffle" /> {dgettext("docs", "Shuffle")}
        </.button>
      </div>
      <.site_switch code={@code} site_theme={@site_theme} />
      <.button class="w-full max-md:hidden" phx-click="dialog" phx-value-name="code">
        {dgettext("docs", "Get code")}
      </.button>
    </div>
    """
  end

  attr :id, :string, required: true
  attr :panel, :string, required: true
  attr :failures, :integer, required: true

  defp nav_buttons(assigns) do
    ~H"""
    <div
      role="group"
      aria-label={dgettext("docs", "Settings shown")}
      class="flex w-full rounded-lg bg-muted p-[3px]"
    >
      <button
        :for={
          {value, name} <- [
            {"choices", dgettext("docs", "Look")},
            {"colours", dgettext("docs", "Own colours")},
            {"checks", dgettext("docs", "Contrast")}
          ]
        }
        type="button"
        phx-click="panel"
        value={value}
        aria-pressed={to_string(@panel == value)}
        class={[
          "inline-flex h-7 min-w-0 flex-auto items-center justify-center gap-1.5 rounded-md px-2 text-sm font-medium whitespace-nowrap",
          if(@panel == value,
            do: "bg-background text-foreground shadow-sm dark:bg-input/30",
            else: "text-muted-foreground hover:text-foreground"
          )
        ]}
      >
        {name}
        <span
          :if={value == "checks" and @failures > 0}
          class="inline-flex min-w-5 items-center justify-center rounded-xs bg-destructive px-1 text-xs text-white tabular-nums dark:bg-destructive/60"
        >
          {@failures}<span class="sr-only">{dgettext("docs", "pairs fail")}</span>
        </span>
      </button>
    </div>
    """
  end

  defp steps(past, future, theme) do
    [
      {"undo", "undo-2", dgettext("docs", "Undo"), past == []},
      {"redo", "redo-2", dgettext("docs", "Redo"), future == []},
      {"reset", "rotate-ccw", dgettext("docs", "Reset"), theme == %Theme{}}
    ]
  end

  attr :code, :string, required: true
  attr :site_theme, :string, default: nil

  defp site_switch(assigns) do
    ~H"""
    <div class="flex items-center gap-2 [&>form]:flex-1 [&_button]:w-full">
      <.form
        :if={@site_theme != @code}
        for={%{}}
        action={"/theme/#{@code}/use"}
        method="post"
      >
        <.button type="submit" variant="outline" size="sm">
          <.glyph name="monitor" /> {dgettext("docs", "Use on this site")}
        </.button>
      </.form>
      <MojaUIDocsWeb.SiteThemeBar.stop :if={@site_theme} />
    </div>
    """
  end

  ## Ready-made choices

  attr :id, :string, required: true
  attr :side, :string, required: true
  attr :theme, :map, required: true
  attr :locks, :list, required: true
  attr :colours, :map, required: true

  defp choices(assigns) do
    ~H"""
    <div class="divide-y">
      <ul :for={group <- ThemeBuilder.groups()} class="space-y-1 py-2 first:pt-0">
        <li :for={field <- group} class="relative">
          <.popover id={"#{@id}-#{field}"}>
            <.popover_trigger
              for={"#{@id}-#{field}"}
              variant="ghost"
              class="h-auto w-full justify-between py-1.5 ps-2 pe-10 text-start"
              data-field={field}
            >
              <span class="grid min-w-0">
                <span class="text-xs font-normal text-muted-foreground">
                  {ThemeBuilder.field(field)}
                </span>
                <span class="truncate">{ThemeBuilder.choice(field, Map.fetch!(@theme, field))}</span>
              </span>
              <.sample field={field} value={Map.fetch!(@theme, field)} theme={@theme} />
            </.popover_trigger>
            <.popover_content
              for={"#{@id}-#{field}"}
              side={@side}
              side_offset={if @side == "right", do: 12, else: 4}
              class="flex max-h-(--available-height) w-64 flex-col p-0"
            >
              <.popover_header class="border-b px-3 py-2.5">
                <.popover_title for={"#{@id}-#{field}"} class="text-sm">
                  {ThemeBuilder.field(field)}
                </.popover_title>
                <.popover_description for={"#{@id}-#{field}"} class="text-xs">
                  {ThemeBuilder.about(field)}
                </.popover_description>
              </.popover_header>
              <form
                id={"#{@id}-#{field}-form"}
                phx-change="choose"
                class="max-h-96 overflow-y-auto p-1"
                role="radiogroup"
                aria-labelledby={"#{@id}-#{field}-title"}
              >
                <div
                  :for={{kind, name, values} <- ThemeBuilder.option_groups(field)}
                  role={name && "group"}
                  aria-labelledby={name && "#{@id}-#{field}-#{kind}"}
                >
                  <p
                    :if={name}
                    id={"#{@id}-#{field}-#{kind}"}
                    class="px-2 pt-3 pb-1 text-xs font-medium text-muted-foreground"
                  >
                    {name}
                  </p>
                  <label
                    :for={value <- values}
                    class="relative flex min-h-9 cursor-default items-center gap-2 rounded-sm px-2 text-sm hover:bg-accent hover:text-accent-foreground has-checked:font-medium has-focus-visible:outline-2 has-focus-visible:-outline-offset-2 has-focus-visible:outline-ring"
                  >
                    <input
                      type="radio"
                      name={field}
                      value={value}
                      checked={Map.fetch!(@theme, field) == value}
                      class="peer sr-only"
                    />
                    <.sample
                      :if={field not in [:heading, :font]}
                      field={field}
                      value={value}
                      theme={@theme}
                    />
                    <span
                      class={["min-w-0 flex-1 truncate", kind && "text-base"]}
                      style={kind && "font-family:#{sample_font(value)}"}
                    >
                      {ThemeBuilder.choice(field, value)}
                    </span>
                    <.glyph name="check" class="invisible size-4 peer-checked:visible" />
                  </label>
                </div>
              </form>
            </.popover_content>
          </.popover>
          <.lock field={field} name={ThemeBuilder.field(field)} locked={field in @locks} />
        </li>
      </ul>
    </div>
    """
  end

  # A font of which this page has only the letters of its name and "Aa" (font-names.css).
  defp sample_font("system"), do: "ui-sans-serif, system-ui, sans-serif"
  defp sample_font(id), do: "sample-#{id}, ui-sans-serif, system-ui, sans-serif"

  attr :field, :atom, required: true
  attr :name, :string, required: true
  attr :locked, :boolean, required: true

  defp lock(assigns) do
    ~H"""
    <button
      type="button"
      phx-click="lock"
      phx-value-field={@field}
      aria-pressed={to_string(@locked)}
      aria-label={dgettext("docs", "Keep when shuffling: %{name}", name: @name)}
      title={dgettext("docs", "Keep when shuffling: %{name}", name: @name)}
      class={[
        "absolute end-1 top-1/2 inline-flex size-7 -translate-y-1/2 items-center justify-center rounded-md hover:bg-accent hover:text-accent-foreground",
        if(@locked, do: "text-foreground", else: "text-muted-foreground")
      ]}
    >
      <.glyph name={if @locked, do: "lock", else: "lock-open"} class="size-3.5" />
    </button>
    """
  end

  attr :field, :atom, required: true
  attr :value, :string, required: true
  attr :theme, :map, required: true

  # A small picture of a choice. The colours are the choice's own, not the page's, so they
  # come as inline values.
  defp sample(%{field: field} = assigns) when field in [:style, :radius] do
    style = Catalog.style(if field == :style, do: assigns.value, else: assigns.theme.style)

    radius =
      if field == :radius, do: Catalog.radius(assigns.value) || style.radius, else: style.radius

    [_, card | _] = style.elevations

    assigns =
      assign(
        assigns,
        :look,
        "border-radius:min(calc(#{radius} * 0.8), 0.7rem);border-width:#{style.border};box-shadow:#{card}"
      )

    ~H"""
    <span aria-hidden="true" class="h-5 w-7 shrink-0 border-foreground/60 bg-background" style={@look}></span>
    """
  end

  defp sample(%{field: field} = assigns) when field in [:base, :accent] do
    theme = Map.put(assigns.theme, field, assigns.value)
    token = if field == :base, do: "muted-foreground", else: "primary"
    theme = %{theme | own: %{}}

    assigns =
      assign(assigns,
        light: Theme.values(theme).light[token],
        dark: Theme.values(theme).dark[token]
      )

    ~H"""
    <span aria-hidden="true" class="flex size-5 shrink-0 overflow-hidden rounded-full border">
      <span class="flex-1" style={"background:#{@light}"}></span>
      <span class="flex-1" style={"background:#{@dark}"}></span>
    </span>
    """
  end

  defp sample(%{field: :charts} = assigns) do
    assigns = assign(assigns, :colours, Catalog.charts(assigns.value, :light))

    ~H"""
    <span aria-hidden="true" class="flex h-5 shrink-0 items-end gap-0.5">
      <span
        :for={{colour, height} <- Enum.zip(@colours, ~w(60% 100% 75% 45% 85%))}
        class="w-1"
        style={"background:#{colour};height:#{height}"}
      ></span>
    </span>
    """
  end

  defp sample(%{field: field} = assigns) when field in [:heading, :font] do
    name = if assigns.value == "same", do: assigns.theme.font, else: assigns.value
    assigns = assign(assigns, :family, sample_font(name))

    ~H"""
    <span aria-hidden="true" class="shrink-0 text-base" style={"font-family:#{@family}"}>Aa</span>
    """
  end

  defp sample(%{field: :menu} = assigns) do
    ~H"""
    <span
      aria-hidden="true"
      class={[
        "grid h-5 w-7 shrink-0 content-center gap-0.5 rounded-xs border px-1 *:h-px",
        if(@value in ~w(inverted inverted-translucent),
          do: "bg-foreground *:bg-background",
          else: "bg-background *:bg-foreground"
        ),
        @value in ~w(translucent inverted-translucent) && "border-dashed opacity-75"
      ]}
    >
      <span></span><span class="w-3/4"></span><span></span>
    </span>
    """
  end

  defp sample(%{field: :menu_accent} = assigns) do
    ~H"""
    <span
      aria-hidden="true"
      class="grid h-5 w-7 shrink-0 content-center gap-0.5 rounded-xs border bg-background px-1"
    >
      <span class="h-px bg-foreground"></span>
      <span class={["h-1.5", if(@value == "bold", do: "bg-primary", else: "bg-muted-foreground/65")]}></span>
      <span class="h-px bg-foreground"></span>
    </span>
    """
  end

  # As long a bar as the movement takes.
  defp sample(%{field: :motion} = assigns) do
    ~H"""
    <span
      aria-hidden="true"
      class="flex h-5 w-7 shrink-0 items-center rounded-xs border bg-background px-1"
    >
      <span class="h-1 bg-foreground" style={"width:calc(#{Catalog.motion(@value)} * 62.5%)"}></span>
    </span>
    """
  end

  ## Own colours

  attr :id, :string, required: true
  attr :theme, :map, required: true
  attr :mode, :atom, required: true
  attr :colours, :map, required: true
  attr :rejected, :map, required: true
  attr :locked, :boolean, required: true

  defp own_colours(assigns) do
    ~H"""
    <div class="relative flex items-center gap-2 pe-10">
      <.mode_buttons mode={@mode} />
      <.lock field={:own} name={dgettext("docs", "Own colours")} locked={@locked} />
    </div>
    <p class="py-3 text-xs text-muted-foreground">
      {dgettext(
        "docs",
        "Type hex or oklch(), or pick. A colour outside sRGB is clipped. Look at Contrast afterwards."
      )}
    </p>
    <form
      id={"#{@id}-colours-#{@mode}"}
      phx-change="colour"
      phx-submit="colour"
      onsubmit="return false"
      class="space-y-4"
    >
      <fieldset :for={{name, tokens} <- ThemeBuilder.token_groups()} class="min-w-0">
        <legend class="mb-1 text-xs font-medium text-muted-foreground">{name}</legend>
        <div
          :for={token <- tokens}
          class="flex items-center gap-2 py-1"
        >
          <.colour_row
            id={"#{@id}-#{@mode}-#{token}"}
            token={token}
            mode={@mode}
            hex={Color.to_hex(opaque(@colours, token))}
            own={Map.has_key?(@theme.own, {@mode, token})}
            rejected={@rejected[token]}
          />
        </div>
      </fieldset>
    </form>
    """
  end

  attr :mode, :atom, required: true

  defp mode_buttons(assigns) do
    ~H"""
    <.range_buttons
      label={dgettext("docs", "Colours for")}
      items={[
        %{value: "light", label: dgettext("docs", "Light")},
        %{value: "dark", label: dgettext("docs", "Dark")}
      ]}
      value={Atom.to_string(@mode)}
      on_change="colour-mode"
    />
    """
  end

  # A line of the dark theme is white with little alpha; a colour field knows no alpha, so
  # it shows what the eye sees: the line on the page.
  defp opaque(colours, token) do
    under = if String.starts_with?(token, "sidebar"), do: "sidebar", else: "background"
    Color.over(colours[token], 1.0, colours[under])
  end

  attr :id, :string, required: true
  attr :token, :string, required: true
  attr :mode, :atom, required: true
  attr :hex, :string, required: true
  attr :own, :boolean, required: true
  attr :rejected, :string, default: nil

  defp colour_row(assigns) do
    ~H"""
    <input
      type="color"
      id={"#{@id}-pick"}
      name={"pick[#{@token}]"}
      value={@hex}
      phx-debounce="150"
      aria-label={dgettext("docs", "Pick %{token}", token: "--" <> @token)}
      class="size-7 shrink-0 cursor-pointer appearance-none overflow-hidden rounded-md border bg-transparent p-0 [&::-moz-color-swatch]:border-0 [&::-webkit-color-swatch]:border-0 [&::-webkit-color-swatch-wrapper]:p-0"
    />
    <label
      for={"#{@id}-text"}
      title={@token}
      class={["min-w-0 flex-1 truncate font-mono text-xs", @own && "font-medium"]}
    >
      {@token}
    </label>
    <span class="grid">
      <input
        type="text"
        id={"#{@id}-text"}
        name={"text[#{@token}]"}
        value={@rejected || @hex}
        phx-debounce="500"
        spellcheck="false"
        autocomplete="off"
        aria-invalid={@rejected && "true"}
        aria-describedby={@rejected && "#{@id}-error"}
        class="h-7 w-20 rounded-md border border-input bg-transparent px-2 font-mono text-xs outline-none focus-visible:ring-[1.5px] focus-visible:ring-ring focus-visible:ring-inset aria-invalid:border-destructive dark:bg-input/30"
      />
      <span
        :if={@rejected}
        id={"#{@id}-error"}
        role="alert"
        class="w-20 pt-1 text-xs text-destructive"
      >
        {dgettext("docs", "Not a colour")}
      </span>
    </span>
    <button
      type="button"
      phx-click="drop-colour"
      phx-value-token={@token}
      phx-value-mode={@mode}
      aria-label={dgettext("docs", "Take back %{token}", token: "--" <> @token)}
      class={[
        "inline-flex size-6 shrink-0 items-center justify-center rounded-md text-muted-foreground hover:bg-accent hover:text-accent-foreground",
        !@own && "invisible"
      ]}
    >
      <.glyph name="x" class="size-3.5" />
    </button>
    """
  end

  ## Contrast

  attr :id, :string, required: true
  attr :pairs, :list, required: true
  attr :failures, :list, required: true
  attr :colours, :map, required: true

  defp checks(assigns) do
    ~H"""
    <div role="status" class="flex gap-2 py-1 text-sm">
      <.glyph
        name={if @failures == [], do: "circle-check", else: "triangle-alert"}
        class={["mt-0.5 size-4", if(@failures == [], do: "text-success", else: "text-destructive")]}
      />
      <p :if={@failures == []}>
        {dgettext("docs", "All %{count} pairs pass, in light and in dark.", count: length(@pairs))}
      </p>
      <p :if={@failures != []}>
        {dgettext("docs", "%{failed} of %{count} pairs fail.",
          failed: length(@failures),
          count: length(@pairs)
        )}
      </p>
    </div>
    <p class="pb-3 text-xs text-muted-foreground">
      {dgettext(
        "docs",
        "Text needs 4.5:1. The outlines of controls, the focus outline and chart colours need 3:1. Not measured: outlines of text fields, dividers, disabled parts, and a red menu item while it is highlighted."
      )}
    </p>

    <ul :if={@failures != []} id={"#{@id}-failures"} class="divide-y border-y">
      <li :for={pair <- @failures} class="space-y-2 py-3">
        <.pair pair={pair} colours={@colours[pair.mode]} />
        <.button
          :if={pair.offer}
          variant="outline"
          size="xs"
          phx-click="mend"
          phx-value-mode={pair.mode}
          phx-value-token={elem(pair.offer, 0)}
          phx-value-colour={elem(pair.offer, 1)}
        >
          <span
            aria-hidden="true"
            class="size-3 rounded-xs border"
            style={"background:#{elem(pair.offer, 1)}"}
          ></span>
          {dgettext("docs", "Make %{token} %{colour}",
            token: elem(pair.offer, 0),
            colour: elem(pair.offer, 1)
          )}
        </.button>
        <p :if={!pair.offer} class="text-xs text-muted-foreground">
          {dgettext("docs", "No single colour mends this without breaking another pair. Change both.")}
        </p>
      </li>
    </ul>

    <details :for={mode <- [:light, :dark]} class="group border-b">
      <summary class="flex h-10 cursor-default items-center justify-between rounded-md text-sm font-medium">
        {if mode == :light,
          do: dgettext("docs", "Every pair, light"),
          else: dgettext("docs", "Every pair, dark")}
        <span class="text-xs font-normal text-muted-foreground tabular-nums">
          {Enum.count(@pairs, &(&1.mode == mode))}
        </span>
      </summary>
      <ul class="space-y-3 pb-3">
        <li :for={pair <- @pairs} :if={pair.mode == mode}>
          <.pair pair={pair} colours={@colours[mode]} />
        </li>
      </ul>
    </details>
    """
  end

  attr :pair, :map, required: true
  attr :colours, :map, required: true

  defp pair(assigns) do
    ~H"""
    <div class="flex items-start gap-2" data-pair={spoken(@pair.text) <> " on " <> spoken(@pair.on)}>
      <span
        aria-hidden="true"
        class="relative grid size-7 shrink-0 place-items-center overflow-hidden rounded-md border text-xs font-semibold"
        style={"background:#{seen(@pair.on, @colours)}"}
      >
        <span :if={@pair.kind == :text} style={"color:#{seen(@pair.text, @colours, @pair.on)}"}>Aa</span>
        <span
          :if={@pair.kind == :shape}
          class="size-3 rounded-full"
          style={"background:#{seen(@pair.text, @colours, @pair.on)}"}
        ></span>
      </span>
      <p class="min-w-0 flex-1 font-mono text-xs/4 wrap-break-word">
        {spoken(@pair.text)}
        <span class="block text-muted-foreground">
          {dgettext("docs", "on %{surface}", surface: spoken(@pair.on))}
        </span>
      </p>
      <p class="text-end text-xs/4 tabular-nums">
        <span class={["font-medium", !@pair.pass? && "text-destructive"]}>
          {ratio(@pair.ratio)}
        </span>
        <span :if={!@pair.pass?} class="block text-muted-foreground">
          {dgettext("docs", "%{mode}, needs %{needs}",
            mode:
              if(@pair.mode == :light, do: dgettext("docs", "light"), else: dgettext("docs", "dark")),
            needs: @pair.needs
          )}
        </span>
      </p>
    </div>
    """
  end

  # Rounded down, so a pair that fails never reads as one that passes.
  defp ratio(value), do: "#{Float.floor(value, 2)}:1"

  defp spoken([top | _]), do: spoken(top)
  defp spoken({token, alpha}), do: "#{token} #{round(alpha * 100)}%"
  defp spoken(token), do: token

  defp seen(on, colours) do
    on
    |> List.wrap()
    |> Enum.reverse()
    |> Enum.reduce(colours["background"], &lay(&1, &2, colours))
    |> Color.to_hex()
  end

  defp seen(text, colours, on),
    do: text |> lay(Color.parse!(seen(on, colours)), colours) |> Color.to_hex()

  defp lay("white", _under, _colours), do: {1.0, 1.0, 1.0, 1.0}
  defp lay({token, alpha}, under, colours), do: Color.over(colours[token], alpha, under)
  defp lay(token, under, colours), do: Color.over(colours[token], 1.0, under)

  ## Dialogs

  attr :open, :boolean, required: true
  attr :theme, :map, required: true
  attr :code, :string, required: true

  defp code_dialog(assigns) do
    assigns = assign(assigns, :fonts, Theme.fonts(assigns.theme))

    ~H"""
    <.dialog id="get-code" open={@open} on_open_change="dialog">
      <.dialog_content for="get-code" class="max-h-[85svh] grid-cols-1 overflow-y-auto sm:max-w-2xl">
        <.dialog_header>
          <.dialog_title for="get-code">{dgettext("docs", "Get code")}</.dialog_title>
          <.dialog_description for="get-code">
            {dgettext("docs", "The theme is values in one file of your app. No component changes.")}
          </.dialog_description>
        </.dialog_header>
        <.tabs :if={@open} id="get-code-tabs" value="new">
          <div class="overflow-x-auto">
            <.tabs_list for="get-code-tabs" label={dgettext("docs", "Where the theme goes")}>
              <.tabs_trigger for="get-code-tabs" value="new">
                {dgettext("docs", "New app")}
              </.tabs_trigger>
              <.tabs_trigger for="get-code-tabs" value="existing">
                {dgettext("docs", "App with mojaui")}
              </.tabs_trigger>
              <.tabs_trigger for="get-code-tabs" value="css">{dgettext("docs", "CSS")}</.tabs_trigger>
              <.tabs_trigger for="get-code-tabs" value="prompt">
                {dgettext("docs", "For AI tools")}
              </.tabs_trigger>
            </.tabs_list>
          </div>
          <.tabs_content for="get-code-tabs" value="new" selected class="pt-2 text-sm">
            <div class="grid min-w-0 gap-4">
              <p>
                {dgettext(
                  "docs",
                  "Add mojaui to the app as the installation guide says, but give init the preset:"
                )}
                <.link
                  href="/docs/installation"
                  class="font-medium text-link underline underline-offset-4"
                >{dgettext("docs", "Installation")}</.link>
              </p>
              <.source id="code-new" code={ThemeBuilder.new_app(@code)} lang="bash" />
              <.font_steps :if={@fonts != []} id="new" theme={@theme} fonts={@fonts} />
            </div>
          </.tabs_content>
          <.tabs_content for="get-code-tabs" value="existing" class="pt-2 text-sm">
            <div class="grid min-w-0 gap-4">
              <p>
                {dgettext(
                  "docs",
                  "This changes token values in assets/css/moja_ui.css and nothing else."
                )}
              </p>
              <.source id="code-existing" code={ThemeBuilder.existing_app(@code)} lang="bash" />
              <p class="text-muted-foreground">
                {dgettext(
                  "docs",
                  "Values you have edited yourself are listed and kept. Add --replace-edits to take the preset's, or --dry-run to look first."
                )}
              </p>
              <.font_steps :if={@fonts != []} id="existing" theme={@theme} fonts={@fonts} />
            </div>
          </.tabs_content>
          <.tabs_content for="get-code-tabs" value="css" class="pt-2 text-sm">
            <div class="grid min-w-0 gap-4">
              <div class="flex flex-wrap items-center justify-between gap-2">
                <p>{dgettext("docs", "The whole file, for assets/css/moja_ui.css.")}</p>
                <.button variant="outline" size="sm" href={"/theme/#{@code}/moja_ui.css"} download>
                  <.glyph name="download" /> {dgettext("docs", "Download")}
                </.button>
              </div>
              <.source
                id="code-css"
                code={ThemeBuilder.file(@theme)}
                lang="css"
                title="moja_ui.css"
                max_lines={13}
              />
              <.font_steps :if={@fonts != []} id="css" theme={@theme} fonts={@fonts} />
            </div>
          </.tabs_content>
          <.tabs_content for="get-code-tabs" value="prompt" class="pt-2 text-sm">
            <div class="grid min-w-0 gap-4">
              <p>
                {dgettext(
                  "docs",
                  "Give this to the AI tool that works in your app. It is in English."
                )}
              </p>
              <.source
                id="code-prompt"
                code={ThemeBuilder.prompt(@theme, @code)}
                title="prompt.md"
                max_lines={13}
                wrap
              />
            </div>
          </.tabs_content>
        </.tabs>
      </.dialog_content>
    </.dialog>
    """
  end

  attr :id, :string, required: true
  attr :theme, :map, required: true
  attr :fonts, :list, required: true

  defp font_steps(assigns) do
    ~H"""
    <section class="grid min-w-0 gap-3 border-t pt-4">
      <h3 class="font-medium">
        {dgettext("docs", "The font: %{names}", names: Enum.map_join(@fonts, ", ", & &1.name))}
      </h3>
      <p>
        {dgettext(
          "docs",
          "Serve it from your own app. Until then the system's font shows. Fetch the files (SIL Open Font License 1.1):"
        )}
      </p>
      <.source id={"font-files-#{@id}"} code={ThemeBuilder.font_commands(@theme)} lang="bash" />
      <p>{dgettext("docs", "Then add this to assets/css/app.css, after the imports:")}</p>
      <.source
        id={"font-face-#{@id}"}
        code={Theme.font_css(@theme)}
        lang="css"
        max_lines={8}
      />
    </section>
    """
  end

  attr :open, :boolean, required: true
  attr :error, :string, default: nil

  defp open_dialog(assigns) do
    ~H"""
    <.dialog id="open-code" open={@open} on_open_change="dialog">
      <.dialog_content for="open-code" class="sm:max-w-md">
        <.dialog_header>
          <.dialog_title for="open-code">{dgettext("docs", "Open code")}</.dialog_title>
          <.dialog_description for="open-code">
            {dgettext("docs", "Paste a preset code, or a link to this page.")}
          </.dialog_description>
        </.dialog_header>
        <form :if={@open} id="open-code-form" phx-submit="open-preset" class="grid gap-3">
          <label for="open-code-input" class="text-sm font-medium">{dgettext("docs", "Preset code")}</label>
          <input
            type="text"
            id="open-code-input"
            name="code"
            autocomplete="off"
            spellcheck="false"
            autofocus
            aria-invalid={@error && "true"}
            aria-describedby={@error && "open-code-error"}
            class="h-9 w-full rounded-md border border-input bg-transparent px-3 font-mono text-sm outline-none focus-visible:ring-[1.5px] focus-visible:ring-ring focus-visible:ring-inset aria-invalid:border-destructive dark:bg-input/30"
          />
          <p :if={@error} id="open-code-error" role="alert" class="text-sm text-destructive">
            {@error}
          </p>
          <.button type="submit" class="justify-self-end">{dgettext("docs", "Open")}</.button>
        </form>
        <section class="border-t pt-4 text-sm max-md:hidden">
          <h3 class="mb-2 font-medium">{dgettext("docs", "Keys")}</h3>
          <dl class="grid grid-cols-2 gap-x-6 gap-y-1.5">
            <div :for={{name, keys} <- shortcuts()} class="flex items-center justify-between gap-2">
              <dt class="text-muted-foreground">{name}</dt>
              <dd class="flex gap-1">
                <.kbd :for={key <- keys}>{key}</.kbd>
              </dd>
            </div>
          </dl>
        </section>
      </.dialog_content>
    </.dialog>
    """
  end

  defp shortcuts do
    [
      {dgettext("docs", "Shuffle"), ["R"]},
      {dgettext("docs", "Reset"), ["Shift", "R"]},
      {dgettext("docs", "Undo"), ["Ctrl / ⌘", "Z"]},
      {dgettext("docs", "Redo"), ["Ctrl / ⌘", "Shift", "Z"]},
      {dgettext("docs", "Light or dark"), ["D"]},
      {dgettext("docs", "Open code"), ["O"]},
      {dgettext("docs", "Get code"), ["C"]}
    ]
  end

  defp builder_script(assigns) do
    ~H"""
    <script :type={Phoenix.LiveView.ColocatedHook} name=".ThemeBuilder">
      const KEPT = "moja-docs:theme-steps";

      export default {
        mounted() {
          this.onKey = (e) => this.key(e);
          this.onClick = (e) => this.copy(e);
          this.onFocus = (e) => (this.last = e.target);
          this.onBlur = () => this.keepFocus();
          this.seen = new Map();
          this.onLoad = (e) => e.target.matches?.("[data-theme-preview]") && this.frame(e.target);
          window.addEventListener("keydown", this.onKey);
          window.addEventListener("blur", this.onBlur);
          document.addEventListener("focusin", this.onFocus);
          this.el.addEventListener("click", this.onClick);
          // `load` does not bubble, so it is caught on the way down.
          this.el.addEventListener("load", this.onLoad, true);
          this.onSite = () => this.site();
          window.addEventListener("moja-docs:toggle-theme", this.onSite);
          this.site();
          this.restore();
          this.paint();
        },

        // The preview starts as the site is, light or dark.
        site() {
          const mode = document.documentElement.classList.contains("dark") ? "dark" : "light";
          if (mode === this.mode) return;
          if (this.mode || mode === "dark") this.pushEvent("site-mode", { mode });
          this.mode = mode;
        },

        updated() {
          this.paint();
          // The first page after a lost connection knows no steps: it must not overwrite them.
          if (!this.lost) this.keep();
        },

        disconnected() {
          this.lost = true;
        },

        reconnected() {
          this.lost = false;
          this.mode = null;
          this.site();
          this.restore();
        },

        destroyed() {
          window.removeEventListener("keydown", this.onKey);
          window.removeEventListener("blur", this.onBlur);
          document.removeEventListener("focusin", this.onFocus);
          window.removeEventListener("moja-docs:toggle-theme", this.onSite);
        },

        // The frames take the new rules in place.
        paint() {
          this.el.querySelectorAll("[data-theme-preview]").forEach((f) => this.frame(f));
        },

        // The menu that is open in a new preview takes the focus, as a menu does. The person is
        // still here: once for each frame, give it back, unless they went there themselves.
        keepFocus() {
          const frame = document.activeElement;
          const since = this.seen.get(frame);
          if (since === undefined || this.tabbed || frame.matches(":hover")) return;
          this.seen.delete(frame);
          if (Date.now() - since > 10000) return;
          if (this.last?.isConnected && this.last !== frame) this.last.focus({ preventScroll: true });
          else frame.blur();
        },

        frame(frame) {
          if (!frame.mojaSeen) {
            frame.mojaSeen = true;
            this.seen.set(frame, Date.now());
          }
          const doc = frame.contentDocument;
          if (!doc?.body || doc.URL === "about:blank") return;
          const style = doc.getElementById("site-theme");
          if (style && style.dataset.code !== this.el.dataset.code) {
            style.dataset.code = this.el.dataset.code;
            style.textContent = this.el.dataset.css;
            // Charts draw again when the theme on <html> is set.
            doc.documentElement.dataset.theme = frame.dataset.themePreview;
          }
          if (doc.mojaKeys !== this) {
            doc.mojaKeys = this;
            doc.addEventListener("keydown", this.onKey);
          }
        },

        key(e) {
          this.tabbed = e.key === "Tab";
          if (e.defaultPrevented || e.altKey || e.isComposing) return;
          const on = e.target.closest ? e.target : null;
          // Letters belong to a text field, a menu or a list with typeahead, and an open window.
          if (
            on?.closest(
              "input:not([type=radio]):not([type=checkbox]):not([type=color]), textarea, select, " +
                "[contenteditable], [role=menu], [role=listbox], [role=combobox], [role=dialog][aria-modal=true]",
            )
          )
            return;
          const key = e.key.toLowerCase();
          const command = e.metaKey || e.ctrlKey;
          let name = null, value = {};
          if (command && key === "z") name = e.shiftKey ? "redo" : "undo";
          else if (command && key === "y") name = "redo";
          else if (command || e.repeat) return;
          else if (key === "r") name = e.shiftKey ? "reset" : "shuffle";
          else if (e.shiftKey) return;
          else if (key === "d") name = "flip";
          else if (key === "o") [name, value] = ["dialog", { name: "open" }];
          else if (key === "c") [name, value] = ["dialog", { name: "code" }];
          if (!name) return;
          e.preventDefault();
          this.pushEvent(name, value);
        },

        async copy(e) {
          const button = e.target.closest("[data-copy]");
          if (!button) return;
          const text = button.querySelector("[data-copy-text]");
          try {
            await navigator.clipboard.writeText(button.dataset.copy);
          } catch {
            // No clipboard here: select the code, so the person can copy it.
            getSelection().selectAllChildren(text);
            return;
          }
          text.textContent = button.dataset.copied;
          clearTimeout(this.timer);
          this.timer = setTimeout(() => (text.textContent = button.dataset.copy), 1500);
        },

        steps() {
          const { code, past, future } = this.el.dataset;
          const list = (text) => (text ? text.split(" ") : []);
          return { code, past: list(past), future: list(future) };
        },

        keep() {
          try {
            sessionStorage.setItem(KEPT, JSON.stringify(this.steps()));
          } catch {}
        },

        restore() {
          try {
            const kept = JSON.parse(sessionStorage.getItem(KEPT));
            if (kept?.code === this.el.dataset.code && kept.past.length + kept.future.length > 0)
              this.pushEvent("restore", kept);
          } catch {}
        },
      };
    </script>
    """
  end
end
