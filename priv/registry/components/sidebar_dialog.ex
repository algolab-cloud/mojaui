defmodule MojaUI.Components.SidebarDialog do
  @moduledoc """
  A window of settings with a sidebar of sections inside it.

  A block over `dialog` and the parts of `sidebar`. The sections stand at the
  side; on a phone they are one row that scrolls, above the section itself.

      <.sidebar_dialog id="settings" title="Settings" sections={@sections} section={@section}
        on_section="section" open={@open} on_open_change="settings">
        <:trigger>Settings</:trigger>
        …the section's fields…
        <:footer><.button phx-click="save">Save</.button></:footer>
      </.sidebar_dialog>

  A section is `%{id: "sound", label: "Sound", icon: "bell"}`. `on_section`
  sends `id`; the host changes `section` and the content. The window keeps its
  size, so it does not jump between sections.

  ## Keyboard

  Pattern: Dialog (Modal)

  | Key | Action |
  |---|---|
  | `Tab` | Moves through the sections, the content and the close button, and stays inside |
  | `Enter`, `Space` | On a section, shows it |
  | `Escape` | Closes the window and returns focus to the button that opened it |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Dialog
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Sidebar
  import MojaUI.Components.Skeleton, only: [skeleton: 1]

  @moja_ui_name "sidebar_dialog"

  attr :id, :string, required: true, doc: "The dialog's id. Part ids are derived from it."
  attr :title, :string, required: true, doc: "The window's name, over the sections."
  attr :description, :string, default: nil, doc: "Said to a screen reader after the title."

  attr :sections, :list, required: true, doc: "`%{id: …, label: …, icon: …}` maps."
  attr :section, :any, required: true, doc: "The `id` of the section being shown."
  attr :on_section, :any, default: nil, doc: "Sends `id` when a section is pressed."
  attr :target, :any, default: nil, doc: "`phx-target` for the events."

  attr :open, :boolean, default: false, doc: "As on `dialog`."
  attr :on_open_change, :any, default: nil, doc: "As on `dialog`."
  attr :loading, :boolean, default: false, doc: "Placeholders in place of the section."
  attr :class, :any, default: nil, doc: "Merged onto the window."
  attr :rest, :global

  slot :trigger, doc: "What the button that opens it says." do
    attr :variant, :string, doc: "As on `button`. Defaults to `outline`."
  end

  slot :inner_block, required: true, doc: "The section's content."
  slot :footer, doc: "Buttons that stay at the bottom while the content scrolls."

  def sidebar_dialog(assigns) do
    assigns =
      assign(
        assigns,
        :heading,
        Enum.find_value(assigns.sections, "", &(&1.id == assigns.section && &1.label))
      )

    ~H"""
    <.dialog id={@id} open={@open} on_open_change={@on_open_change} target={@target} {@rest}>
      <.dialog_trigger :for={t <- @trigger} for={@id} variant={t[:variant] || "outline"}>
        {render_slot(t)}
      </.dialog_trigger>
      <.dialog_content
        for={@id}
        class={
          cn([
            "h-128 max-h-[calc(100svh-2rem)] gap-0 overflow-hidden p-0 sm:max-w-2xl lg:max-w-4xl",
            @class
          ])
        }
      >
        <div class="flex min-h-0 min-w-0 max-md:flex-col">
          <div class="flex shrink-0 flex-col bg-sidebar text-sidebar-foreground max-md:border-b md:w-56 md:overflow-y-auto md:border-e">
            <.dialog_title for={@id} class="px-4 pt-4 pb-2 text-base">{@title}</.dialog_title>
            <.dialog_description :if={@description} for={@id} class="sr-only">
              {@description}
            </.dialog_description>
            <nav aria-label={@title} class="p-2 max-md:overflow-x-auto max-md:pt-1">
              <.sidebar_menu class="max-md:w-max max-md:flex-row">
                <.sidebar_menu_item :for={section <- @sections}>
                  <.sidebar_menu_button
                    id={"#{@id}-section-#{section.id}"}
                    current={section.id == @section}
                    aria-current={section.id == @section && "true"}
                    phx-click={@on_section}
                    phx-target={@target}
                    phx-value-id={section.id}
                    class="max-md:h-10 max-md:whitespace-nowrap"
                  >
                    <.icon :if={section[:icon]} name={section.icon} />
                    <span>{section.label}</span>
                  </.sidebar_menu_button>
                </.sidebar_menu_item>
              </.sidebar_menu>
            </nav>
          </div>
          <section
            aria-labelledby={"#{@id}-heading"}
            aria-busy={@loading && "true"}
            class="flex min-h-0 min-w-0 flex-1 flex-col"
          >
            <h3 id={"#{@id}-heading"} class="px-4 pt-4 pb-2 font-medium max-md:sr-only md:px-6">
              {@heading}
            </h3>
            <div
              id={"#{@id}-panel"}
              tabindex="0"
              role="group"
              aria-labelledby={"#{@id}-heading"}
              class="min-h-0 flex-1 overflow-y-auto px-4 py-4 md:px-6"
            >
              <div :if={@loading} class="space-y-6">
                <span role="status" class="sr-only">{dgettext("moja_ui", "Loading")}</span>
                <div :for={_ <- 1..3} class="space-y-2">
                  <.skeleton class="h-4 w-32" />
                  <.skeleton class="h-9 w-full" />
                </div>
              </div>
              {if !@loading, do: render_slot(@inner_block)}
            </div>
            <div
              :if={@footer != []}
              class="flex shrink-0 items-center justify-end gap-2 border-t px-4 py-3 md:px-6"
            >
              {render_slot(@footer)}
            </div>
          </section>
        </div>
      </.dialog_content>
    </.dialog>
    """
  end
end
