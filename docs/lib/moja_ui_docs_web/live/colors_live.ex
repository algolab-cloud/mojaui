defmodule MojaUIDocsWeb.ColorsLive do
  @moduledoc """
  `/colors`: the Tailwind palettes (`MojaUIDocs.Palette`). A click on a colour
  copies it in the form that is chosen, which is in the address (`?format=rgb`).
  """
  use Phoenix.LiveView
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Segmented
  import MojaUIDocsWeb.PageComponents

  alias MojaUIDocs.Palette
  alias MojaUIDocsWeb.Layouts

  @formats %{"hex" => :hex, "rgb" => :rgb, "hsl" => :hsl, "oklch" => :oklch, "class" => :class}

  @impl true
  def mount(_params, _session, socket),
    do: {:ok, assign(socket, palettes: Palette.all(), page_title: dgettext("pages", "Colours"))}

  @impl true
  def handle_params(params, _uri, socket) do
    format = if is_map_key(@formats, params["format"]), do: params["format"], else: "hex"
    {:noreply, assign(socket, format: format, form: @formats[format])}
  end

  # A path keeps the page's place, a patch does not move it.
  defp formats do
    [
      %{value: "hex", label: "HEX", patch: "/colors"},
      %{value: "rgb", label: "RGB", patch: "/colors?format=rgb"},
      %{value: "hsl", label: "HSL", patch: "/colors?format=hsl"},
      %{value: "oklch", label: "OKLCH", patch: "/colors?format=oklch"},
      %{value: "class", label: dgettext("pages", "Class"), patch: "/colors?format=class"}
    ]
  end

  # Under a swatch there is no room for the function's name: `251 44 54`.
  defp short(text), do: String.replace(text, ~r/\A[a-z]+\((.*)\)\z/, "\\1")

  # The check mark: dark on the light half of a palette, light on the dark half.
  defp mark(shade) when shade < 500, do: "text-black"
  defp mark(_shade), do: "text-white"

  @impl true
  def render(assigns) do
    assigns = assign(assigns, formats: formats())

    ~H"""
    <Layouts.app locale={@locale} current_path={@current_path} flash={@flash} sidebar={false}>
      <.hero id="colors-hero" title={dgettext("pages", "Every Tailwind colour, one click away")}>
        <p>
          {dgettext(
            "pages",
            "Choose how you want it written, then click a colour to copy it."
          )}
        </p>
        <:actions>
          <.button href="#colors">{dgettext("pages", "Browse the colours")}</.button>
        </:actions>
      </.hero>

      <div id="colors" class="mx-auto max-w-360 scroll-mt-14 px-4 pb-20 sm:px-6">
        <div class="sticky top-14 z-20 -mx-4 flex items-center gap-6 border-b bg-background px-4 py-3 sm:-mx-6 sm:px-6">
          <.segmented_tabs
            items={@formats}
            value={@format}
            label={dgettext("pages", "How a colour is written")}
          />
          <nav aria-label={dgettext("pages", "Palettes")} class="ms-auto max-lg:hidden">
            <ul class="flex">
              <li :for={palette <- @palettes}>
                <a
                  href={"#" <> palette.name}
                  aria-label={palette.name}
                  title={palette.name}
                  class="grid size-7 place-items-center rounded-sm hover:bg-accent"
                >
                  <span
                    class="size-4 rounded-full"
                    style={"background-color: " <> Enum.at(palette.shades, 5).oklch}
                  ></span>
                </a>
              </li>
            </ul>
          </nav>
        </div>

        <section
          :for={palette <- @palettes}
          id={palette.name}
          aria-labelledby={palette.name <> "-title"}
          class="scroll-mt-32 pt-10"
        >
          <h2 id={palette.name <> "-title"} class="mb-3 font-medium capitalize">{palette.name}</h2>
          <ul class="grid grid-cols-3 gap-x-2 gap-y-4 sm:grid-cols-6 lg:grid-cols-11">
            <li :for={colour <- palette.shades} class="min-w-0">
              <.copy_button
                id={"copy-" <> colour.class}
                text={colour[@form]}
                plain
                class="flex w-full flex-col rounded-lg text-start outline-none"
              >
                <span
                  class={[
                    "grid h-16 w-full place-items-center rounded-lg border border-foreground/10 sm:h-20",
                    "ring-offset-2 ring-offset-background group-focus-visible/copy:ring-2 group-focus-visible/copy:ring-ring",
                    mark(colour.shade)
                  ]}
                  style={"background-color: " <> colour.oklch}
                >
                  <.icon
                    name="copy"
                    class="size-4 opacity-0 transition-opacity group-hover/copy:opacity-100 group-data-copied/copy:hidden"
                  />
                  <.icon name="check" class="hidden size-4 group-data-copied/copy:block" />
                </span>
                <span class="mt-1.5 text-xs font-medium tabular-nums">
                  <span class="sr-only">{dgettext("pages", "Copy %{name}", name: palette.name)}</span>
                  {colour.shade}
                </span>
                <span class="font-mono text-[0.6875rem]/4 text-muted-foreground">
                  {short(colour[@form])}
                </span>
              </.copy_button>
            </li>
          </ul>
        </section>
      </div>
    </Layouts.app>
    """
  end
end
