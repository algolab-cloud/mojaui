defmodule MojaUIDocsWeb.PageComponents do
  @moduledoc """
  What the site's full-width pages share (home, blocks, charts, colours and the
  showcases): the hero, the row of page links, the copy button and the way an
  example's code is shown.

  Their text is in the Gettext domain `pages`
  (`docs/priv/gettext/<locale>/LC_MESSAGES/pages.po`).
  """
  use Phoenix.Component
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.CN, only: [cn: 1]
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUIDocsWeb.DocComponents, only: [source: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  alias Phoenix.LiveView.JS

  @doc "The head of a full-width page: a headline, a line of text and its buttons."
  attr :title, :string, required: true
  attr :rest, :global
  slot :note, doc: "A small line above the headline."
  slot :inner_block, required: true, doc: "The text under the headline."
  slot :actions

  def hero(assigns) do
    ~H"""
    <section
      class="mx-auto flex max-w-5xl flex-col items-center gap-3 px-4 pt-10 pb-8 text-center sm:px-6 sm:pt-14 sm:pb-12"
      {@rest}
    >
      <div
        :if={@note != []}
        class="inline-flex items-center gap-1.5 rounded-md bg-muted px-3 py-1 text-xs font-medium text-foreground"
      >
        {render_slot(@note)}
      </div>
      <h1 class="text-3xl font-semibold tracking-tight text-balance sm:text-5xl">{@title}</h1>
      <div class="max-w-2xl text-base text-pretty text-muted-foreground sm:text-lg">
        {render_slot(@inner_block)}
      </div>
      <div :if={@actions != []} class="mt-2 flex flex-wrap items-center justify-center gap-2">
        {render_slot(@actions)}
      </div>
    </section>
    """
  end

  @doc "The small announcement chip at the top of landing pages."
  def announcement(assigns) do
    ~H"""
    <.link
      navigate="/components#new-components"
      class="inline-flex items-center gap-1.5 hover:underline"
    >
      <span>{dgettext("pages", "New: event calendar, Gantt, board and spreadsheet")}</span>
      <.icon name="arrow-right" class="size-3.5 rtl:-scale-x-100" />
    </.link>
    """
  end

  @doc "A component as a card: a picture of it in both themes, and its name."
  attr :page, :map, required: true, doc: "An entry of `MojaUIDocs.Nav.new_components/0`."

  def picture_card(assigns) do
    ~H"""
    <.link
      navigate={@page.path}
      class="group block overflow-hidden rounded-xl border bg-card transition-colors hover:border-ring/60"
      data-picture-card={@page.name}
    >
      <span class="block overflow-hidden border-b bg-muted/40">
        <img
          :for={{theme, class} <- [{"light", "dark:hidden"}, {"dark", "hidden dark:block"}]}
          src={MojaUIDocsWeb.Endpoint.static_path("/images/components/#{@page.name}-#{theme}.webp")}
          alt=""
          width="640"
          height="400"
          loading="lazy"
          decoding="async"
          class={["aspect-8/5 w-full object-cover", class]}
        />
      </span>
      <span class="flex items-center justify-between gap-2 px-4 py-3 text-sm font-medium">
        {@page.title}
        <.icon
          name="arrow-right"
          class="size-4 text-muted-foreground transition-transform duration-(--motion-base) group-hover:translate-x-0.5 rtl:-scale-x-100 rtl:group-hover:-translate-x-0.5"
        />
      </span>
    </.link>
    """
  end

  @doc "The row of links between the pages of one gallery."
  attr :id, :string, required: true
  attr :label, :string, required: true, doc: "The navigation's name."
  attr :current, :string, required: true
  attr :items, :list, required: true, doc: "`{value, text, path}` tuples."
  slot :actions, doc: "Controls at the end of the row."

  def page_nav(assigns) do
    ~H"""
    <div class="flex items-center gap-4">
      <nav id={@id} aria-label={@label} class="-mx-1 min-w-0 overflow-x-auto px-1 py-1">
        <ul class="flex w-max gap-6 sm:gap-8">
          <li :for={{value, text, path} <- @items}>
            <.link
              patch={path}
              aria-current={value == @current && "page"}
              class={[
                "inline-flex h-9 items-center rounded-sm font-medium whitespace-nowrap transition-colors",
                if(value == @current,
                  do: "text-foreground",
                  else: "text-muted-foreground hover:text-foreground"
                )
              ]}
            >
              {text}
            </.link>
          </li>
        </ul>
      </nav>
      <div :if={@actions != []} class="ms-auto flex shrink-0 items-center gap-2">
        {render_slot(@actions)}
      </div>
    </div>
    """
  end

  @doc """
  A button that copies `text`, shows a check mark for two seconds and says so to
  a screen reader. With no inner block it is a square icon button.
  """
  attr :id, :string, required: true
  attr :text, :string, required: true, doc: "What is copied."
  attr :label, :string, default: nil, doc: "The button's name. Required, unless it is plain."
  attr :variant, :string, default: "ghost"
  attr :size, :string, default: "sm"

  attr :plain, :boolean,
    default: false,
    doc: "No looks, icons or name of its own: the inner block has them."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block

  def copy_button(assigns) do
    ~H"""
    <button
      type="button"
      id={@id}
      phx-hook=".CopyText"
      phx-mounted={JS.ignore_attributes("data-copied")}
      data-copy={@text}
      data-copied-text={dgettext("pages", "Copied")}
      data-failed-text={dgettext("pages", "Could not copy")}
      aria-label={!@plain && @label}
      title={!@plain && @label}
      class={
        cn([
          !@plain && button_variants(variant: @variant, size: @size),
          "group/copy",
          @inner_block == [] && "size-8 p-0",
          @class
        ])
      }
      {@rest}
    >
      <.icon :if={!@plain} name="copy" class="group-data-copied/copy:hidden" />
      <.icon :if={!@plain} name="check" class="hidden group-data-copied/copy:block" />
      {render_slot(@inner_block)}
    </button>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".CopyText">
      // Copies `data-copy` and says so in one live region for the whole page.
      const say = (text) => {
        let region = document.getElementById("copy-status");
        if (!region) {
          region = Object.assign(document.createElement("div"), {id: "copy-status", className: "sr-only"});
          region.setAttribute("role", "status");
          document.body.append(region);
        }
        region.textContent = "";
        requestAnimationFrame(() => (region.textContent = text));
      };

      export default {
        mounted() {
          this.el.addEventListener("click", async () => {
            const {copy, copiedText, failedText} = this.el.dataset;
            try {
              await navigator.clipboard.writeText(copy);
            } catch (_) {
              return say(failedText);
            }
            say(`${copiedText}: ${copy.length > 80 ? this.el.getAttribute("aria-label") : copy}`);
            this.el.dataset.copied = "true";
            clearTimeout(this.timer);
            this.timer = setTimeout(() => delete this.el.dataset.copied, 2000);
          });
        },
        destroyed() {
          clearTimeout(this.timer);
        },
      };
    </script>
    """
  end

  @doc "A file's code, with its name, line numbers and a copy button."
  attr :id, :string, required: true
  attr :code, :string, required: true
  attr :title, :string, required: true
  attr :lang, :string, default: "elixir"
  attr :class, :any, default: nil

  def file_code(assigns) do
    ~H"""
    <.source
      id={@id}
      code={@code}
      title={@title}
      lang={@lang}
      line_numbers
      class={@class}
    />
    """
  end
end
