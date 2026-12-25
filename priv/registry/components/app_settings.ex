defmodule MojaUI.Components.AppSettings do
  @moduledoc """
  A settings page: its sections at the side, rows with one control each, and a bar to save.

  A block. The sections are links, so each has an address of its own. Where the
  block is narrower than 48rem they are one row that scrolls.

      <.app_settings id="settings" sections={@sections} section={@section}>
        <.settings_group title="Notifications" description="What we tell you, and where.">
          <.setting label="Email" description="Once a day." for="prefs_email">
            <.switch field={@form[:email]} />
          </.setting>
        </.settings_group>
        <.save_bar :if={@dirty} form="prefs-form" on_discard="discard" />
      </.app_settings>

  A section is `%{id: …, label: …, icon: …}` with `navigate`, `patch` or `href`.

  `settings_group` is one group of rows with its heading; `danger` marks the
  group of the things that cannot be undone. `setting` is one row: what it is at
  the start, its control at the end. `save_bar` stays at the bottom of what
  scrolls while there is something to save; the host says when.

  ## Keyboard

  Pattern: none

  No keys of its own. `Tab` moves through the sections and the controls.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Skeleton, only: [skeleton: 1]

  @moja_ui_name "app_settings"

  attr :id, :string, required: true, doc: "Part ids are derived from it."

  attr :sections, :list,
    required: true,
    doc: "`%{id: …, label: …, icon: …}` maps with `navigate`, `patch` or `href`."

  attr :section, :any, required: true, doc: "The `id` of the section being shown."
  attr :title, :string, default: nil, doc: "The page's heading. Defaults to \"Settings\"."
  attr :description, :string, default: nil, doc: "A line under the title."
  attr :loading, :boolean, default: false, doc: "Placeholders in place of the section."
  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :actions, doc: "Buttons beside the title."
  slot :inner_block, required: true, doc: "The section: `settings_group`s."

  def app_settings(assigns) do
    ~H"""
    <div id={@id} data-slot="app-settings" class={cn(["@container w-full", @class])} {@rest}>
      <div class="mx-auto flex max-w-5xl flex-col gap-6 p-4 md:p-6">
        <div class="flex flex-wrap items-start justify-between gap-4 border-b pb-6">
          <div class="grid gap-1">
            <h1 class="text-xl font-semibold tracking-tight">
              {@title || dgettext("moja_ui", "Settings")}
            </h1>
            <p :if={@description} class="text-sm text-muted-foreground">{@description}</p>
          </div>
          <div :if={@actions != []} class="flex items-center gap-2">{render_slot(@actions)}</div>
        </div>
        <div class="flex min-w-0 flex-col gap-6 @3xl:flex-row @3xl:gap-10">
          <nav
            aria-label={@title || dgettext("moja_ui", "Settings")}
            class="-mx-1 shrink-0 overflow-x-auto p-1 @3xl:w-48 @3xl:overflow-visible"
          >
            <ul class="flex w-max gap-1 @3xl:w-full @3xl:flex-col">
              <li :for={section <- @sections}>
                <.link
                  id={"#{@id}-section-#{section.id}"}
                  navigate={section[:navigate]}
                  patch={section[:patch]}
                  href={section[:href]}
                  aria-current={section.id == @section && "page"}
                  class={[
                    "flex h-10 items-center gap-2 rounded-md px-3 text-sm whitespace-nowrap outline-none @3xl:h-8 @3xl:px-2",
                    "focus-visible:ring-2 focus-visible:ring-ring",
                    if(section.id == @section,
                      do: "bg-accent font-medium text-accent-foreground",
                      else: "text-muted-foreground hover:bg-accent hover:text-accent-foreground"
                    )
                  ]}
                >
                  <.icon :if={section[:icon]} name={section.icon} />{section.label}
                </.link>
              </li>
            </ul>
          </nav>
          <div
            id={"#{@id}-content"}
            aria-busy={@loading && "true"}
            class="flex min-w-0 flex-1 flex-col gap-10"
          >
            <div :if={@loading} class="space-y-6">
              <span role="status" class="sr-only">{dgettext("moja_ui", "Loading")}</span>
              <.skeleton class="h-5 w-40" />
              <div :for={_ <- 1..4} class="flex items-center justify-between gap-6">
                <div class="grid flex-1 gap-2">
                  <.skeleton class="h-4 w-32" />
                  <.skeleton class="h-4 w-full max-w-64" />
                </div>
                <.skeleton class="h-9 w-24" />
              </div>
            </div>
            {if !@loading, do: render_slot(@inner_block)}
          </div>
        </div>
      </div>
    </div>
    """
  end

  @doc "A group of settings with its heading."
  attr :title, :string, required: true
  attr :description, :string, default: nil
  attr :danger, :boolean, default: false, doc: "For what cannot be undone."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The rows: `setting`s."

  def settings_group(assigns) do
    ~H"""
    <section data-slot="settings-group" class={cn(["min-w-0", @class])} {@rest}>
      <h2 class={["font-medium", @danger && "text-destructive"]}>{@title}</h2>
      <p :if={@description} class="mt-1 text-sm text-muted-foreground">{@description}</p>
      <div class={["mt-4 divide-y border-y", @danger && "divide-destructive/30 border-destructive/30"]}>
        {render_slot(@inner_block)}
      </div>
    </section>
    """
  end

  @doc "One setting: its name and a line about it, and its control at the end."
  attr :label, :string, required: true
  attr :description, :string, default: nil
  attr :for, :string, default: nil, doc: "The control's id, which makes the name its label."

  attr :stacked, :boolean,
    default: false,
    doc: "The control under the name where there is little room, for a field."

  attr :class, :any, default: nil
  slot :inner_block, required: true, doc: "The control."

  def setting(assigns) do
    ~H"""
    <div
      data-slot="setting"
      class={
        cn([
          "flex min-h-16 gap-x-6 gap-y-3 py-4",
          if(@stacked,
            do: "flex-col @xl:flex-row @xl:items-center @xl:justify-between",
            else: "items-center justify-between"
          ),
          @class
        ])
      }
    >
      <div class="grid min-w-0 gap-0.5 text-sm">
        <label :if={@for} for={@for} class="font-medium">{@label}</label>
        <span :if={!@for} class="font-medium">{@label}</span>
        <span :if={@description} class="text-muted-foreground">{@description}</span>
      </div>
      <div class={["shrink-0", @stacked && "w-full @xl:w-64"]}>{render_slot(@inner_block)}</div>
    </div>
    """
  end

  @doc "A bar that stays in sight while there is something to save."
  attr :form, :string, default: nil, doc: "The id of the form that \"Save\" submits."
  attr :text, :string, default: nil, doc: "Defaults to \"You have changes that are not saved.\""
  attr :on_discard, :any, default: nil, doc: "Shows \"Discard\" and sends this event."
  attr :target, :any, default: nil, doc: "`phx-target` for `on_discard`."
  attr :loading, :boolean, default: false

  def save_bar(assigns) do
    ~H"""
    <div
      data-slot="save-bar"
      class="sticky bottom-4 z-10 flex flex-wrap items-center gap-x-4 gap-y-2 rounded-lg border bg-popover px-4 py-3 text-sm text-popover-foreground shadow-md"
    >
      <p role="status" class="min-w-0 flex-1 max-sm:basis-full">
        {@text || dgettext("moja_ui", "You have changes that are not saved.")}
      </p>
      <div class="ms-auto flex gap-2">
        <.button
          :if={@on_discard}
          variant="ghost"
          size="sm"
          phx-click={@on_discard}
          phx-target={@target}
        >
          {dgettext("moja_ui", "Discard")}
        </.button>
        <.button type="submit" size="sm" form={@form} loading={@loading}>
          {dgettext("moja_ui", "Save")}
        </.button>
      </div>
    </div>
    """
  end
end
