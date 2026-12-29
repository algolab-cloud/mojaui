defmodule MojaUIDocsWeb.HomeTheme do
  @moduledoc """
  "Make it yours" on the home page: a colour, a grey and corners to choose, on a sample made of
  the registry's components. The theme's tokens are set on the sample alone; the builder at
  `/themes` has all the choices and opens with the same theme.
  """
  use Phoenix.LiveComponent
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Badge, only: [badge: 1]
  import MojaUI.Components.BarList, only: [bar_list: 1]
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Card
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.Label, only: [label: 1]
  import MojaUI.Components.Progress, only: [progress: 1]
  import MojaUI.Components.Segmented, only: [segmented_tabs: 1]
  import MojaUI.Components.Slider, only: [slider: 1]
  import MojaUI.Components.Stat, only: [stat: 1]
  import MojaUI.Components.Switch, only: [switch: 1]

  alias MojaUI.Theme

  @accents ~w(base blue violet red orange emerald teal)
  @radii ~w(none small medium large)

  @impl true
  def mount(socket) do
    {:ok, theme} = Theme.put(%Theme{}, :radius, "medium")
    {:ok, socket |> assign(theme: theme) |> put_accent("blue")}
  end

  @impl true
  def handle_event("accent", %{"value" => accent}, socket) when accent in @accents,
    do: {:noreply, put_accent(socket, accent)}

  def handle_event("radius", %{"value" => radius}, socket) when radius in @radii,
    do: {:noreply, put(socket, :radius, radius)}

  def handle_event("shuffle", _params, socket) do
    theme = socket.assigns.theme
    accent = Enum.random(@accents -- [theme.accent])
    radius = Enum.random(@radii -- [theme.radius])
    {:noreply, socket |> put_accent(accent) |> put(:radius, radius)}
  end

  def handle_event(_event, _params, socket), do: {:noreply, socket}

  # The charts take the main colour too, or a violet theme would keep blue lines.
  defp put_accent(socket, accent) do
    charts = if accent == "base", do: "standard", else: accent
    socket |> put(:accent, accent) |> put(:charts, charts)
  end

  defp put(socket, field, value) do
    {:ok, theme} = Theme.put(socket.assigns.theme, field, value)
    assign(socket, theme: theme)
  end

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        css: css("##{assigns.id}-sample", assigns.theme),
        code: Theme.encode(assigns.theme),
        accents: for(accent <- @accents, do: {accent, name(accent), colour(accent)})
      )

    ~H"""
    <div id={@id} class="grid gap-4 lg:grid-cols-[21rem_1fr]">
      <style id={"#{@id}-css"}>
        <%= Phoenix.HTML.raw(@css) %>
      </style>
      <div class="flex flex-col gap-6 rounded-2xl border border-border/70 bg-card p-5">
        <div class="grid gap-2.5">
          <p id={"#{@id}-colour"} class="text-sm font-medium">{dgettext("pages", "Main colour")}</p>
          <div role="group" aria-labelledby={"#{@id}-colour"} class="flex flex-wrap gap-2">
            <button
              :for={{accent, name, {light, dark}} <- @accents}
              type="button"
              value={accent}
              phx-click="accent"
              phx-target={@myself}
              aria-pressed={to_string(@theme.accent == accent)}
              aria-label={name}
              title={name}
              style={"--light:#{light};--dark:#{dark}"}
              class="grid size-8 place-items-center rounded-full border border-border bg-(--light) text-background outline-none ring-offset-2 ring-offset-background focus-visible:ring-2 focus-visible:ring-ring aria-pressed:ring-2 aria-pressed:ring-foreground dark:bg-(--dark)"
            >
              <.icon :if={@theme.accent == accent} name="check" />
            </button>
          </div>
        </div>
        <div class="grid gap-2.5">
          <p class="text-sm font-medium">{dgettext("pages", "Corners")}</p>
          <.segmented_tabs
            label={dgettext("pages", "Corners")}
            value={@theme.radius}
            items={radii()}
            on_change="radius"
            target={@myself}
          />
        </div>
        <.button variant="outline" size="sm" phx-click="shuffle" phx-target={@myself} class="w-fit">
          <.icon name="sparkles" />{dgettext("pages", "Surprise me")}
        </.button>
        <div class="mt-auto grid gap-3 border-t pt-5">
          <p class="text-sm text-pretty text-muted-foreground">
            {dgettext(
              "pages",
              "The builder has fonts, greys, shadows and movement too. It gives you one file of CSS."
            )}
          </p>
          <.button navigate={"/themes/#{@code}"} size="sm" class="w-fit">
            {dgettext("pages", "Open it in the builder")}
            <.icon name="arrow-right" class="rtl:-scale-x-100" />
          </.button>
        </div>
      </div>
      <div
        id={"#{@id}-sample"}
        class="grid content-center gap-4 rounded-2xl border border-border/70 bg-muted/40 p-4 text-foreground sm:grid-cols-2 sm:p-6"
      >
        <.card class="gap-5 py-5">
          <.card_header class="px-5">
            <.card_title>{dgettext("pages", "Shop today")}</.card_title>
            <.card_description>{dgettext("pages", "Until 14:00")}</.card_description>
            <.card_action>
              <.badge>{dgettext("pages", "Open")}</.badge>
            </.card_action>
          </.card_header>
          <.card_content class="grid gap-5 px-5">
            <dl>
              <.stat
                label={dgettext("pages", "Sales")}
                prefix="TZS"
                value="1,284,000"
                delta="12%"
                delta_dir="up"
                spark={[4, 6, 5, 8, 7, 9, 12]}
              />
            </dl>
            <.bar_list
              title={dgettext("pages", "Best sold")}
              items={[
                %{label: dgettext("pages", "Coffee"), value: 86},
                %{label: dgettext("pages", "Bread"), value: 54},
                %{label: dgettext("pages", "Fruit"), value: 31}
              ]}
            />
          </.card_content>
        </.card>
        <.card class="gap-5 py-5">
          <.card_header class="px-5">
            <.card_title>{dgettext("pages", "New customer")}</.card_title>
            <.card_description>{dgettext("pages", "Step 2 of 3")}</.card_description>
          </.card_header>
          <.card_content class="grid gap-5 px-5">
            <.progress value={66} label={dgettext("pages", "Step 2 of 3")} />
            <div class="grid gap-2">
              <.label for={"#{@id}-name"}>{dgettext("pages", "Name")}</.label>
              <.input id={"#{@id}-name"} name="name" value="Amina Juma" autocomplete="off" />
            </div>
            <div class="flex items-center justify-between gap-3">
              <.label for={"#{@id}-sms"}>{dgettext("pages", "Messages by SMS")}</.label>
              <.switch id={"#{@id}-sms"} name="sms" checked />
            </div>
            <.slider
              id={"#{@id}-limit"}
              name="limit"
              value={60}
              aria-label={dgettext("pages", "Credit limit")}
            />
            <div class="flex gap-2">
              <.button type="button" class="flex-1">{dgettext("pages", "Save")}</.button>
              <.button type="button" variant="outline">{dgettext("pages", "Cancel")}</.button>
            </div>
          </.card_content>
        </.card>
      </div>
    </div>
    """
  end

  defp css(at, theme) do
    %{shared: shared, light: light, dark: dark} = Theme.values(theme)

    rule(at, Map.merge(shared, light)) <>
      rule(".dark #{at}, [data-theme=\"dark\"] #{at}", dark)
  end

  defp rule(selector, values),
    do: "#{selector}{" <> Enum.map_join(values, "", fn {k, v} -> "--#{k}:#{v};" end) <> "}"

  defp colour(accent) do
    {:ok, theme} = Theme.put(%Theme{}, :accent, accent)
    values = Theme.values(theme)
    {values.light["primary"], values.dark["primary"]}
  end

  defp radii do
    [
      %{value: "none", label: dgettext("pages", "None")},
      %{value: "small", label: dgettext("pages", "Small")},
      %{value: "medium", label: dgettext("pages", "Medium")},
      %{value: "large", label: dgettext("pages", "Large")}
    ]
  end

  defp name("base"), do: dgettext("pages", "Black and white")
  defp name("blue"), do: dgettext("pages", "Blue")
  defp name("violet"), do: dgettext("pages", "Violet")
  defp name("red"), do: dgettext("pages", "Red")
  defp name("orange"), do: dgettext("pages", "Orange")
  defp name("emerald"), do: dgettext("pages", "Emerald")
  defp name("teal"), do: dgettext("pages", "Teal")
end
