defmodule MojaUI.Components.ListState do
  @moduledoc """
  What a list or a table shows when it has no rows: nothing yet, failed, or loading.

  Markup only, no JavaScript. A list is always in one of four states: its rows,
  or one of these three. Render one of them in the place of the rows, never a
  blank frame.

      <.list_skeleton :if={@loading} />
      <.list_error :if={@error} on_retry="reload" />
      <.list_empty :if={@calls == []} title="No calls yet" />

    * `list_empty` is an icon tile, a title, a line of text and an optional
      action, built from the parts of `empty`. Use it both for a list with
      nothing in it yet and for filters that match nothing, with a text that says
      which one it is.
    * `list_error` is a message with a "Try again" button that sends `on_retry`.
      It has `role="alert"`, so it is announced when it appears.
    * `list_skeleton` is `rows` placeholder rows with the hidden text "Loading".

  They bring no border of their own: the list, the card or the table around them
  has it. Every text has a translated default; pass your own through `dgettext`
  to say what the list holds.

  ## Keyboard

  Pattern: none

  No keys of its own. The "Try again" button and the action are ordinary buttons.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Empty
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Skeleton, only: [skeleton: 1]

  @moja_ui_name "list_state"

  # The line widths of a skeleton row, shifted by one from row to row so the rows
  # do not look stamped.
  @widths ~w(w-40 w-24 w-16 w-32 w-20 w-28)

  @doc "Nothing to show: an icon, a title, a line of text and an action."
  attr :icon, :string, default: "inbox", doc: "The name of the `icon/1` in the tile."

  attr :title, :string,
    default: nil,
    doc: "Defaults to the translated \"Nothing here yet\"."

  attr :description, :string, default: nil, doc: "The line under the title."

  attr :size, :string,
    default: "default",
    values: ~w(default sm),
    doc: "`sm` takes less room, for a list in a card or a column."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :action, doc: "A button under the text, such as \"Clear filters\" or \"Add the first\"."

  def list_empty(assigns) do
    ~H"""
    <.empty size={@size} class={cn([@size != "sm" && "md:p-10", @class])} {@rest}>
      <.empty_header>
        <.empty_media variant="icon"><.icon name={@icon} class="size-6" /></.empty_media>
        <.empty_title>{@title || dgettext("moja_ui", "Nothing here yet")}</.empty_title>
        <.empty_description :if={@description}>{@description}</.empty_description>
      </.empty_header>
      <.empty_content :if={@action != []}>{render_slot(@action)}</.empty_content>
    </.empty>
    """
  end

  @doc "The rows could not be loaded: a message and a button to try again."
  attr :message, :string,
    default: nil,
    doc: "Defaults to the translated \"Could not load. Check the connection and try again.\""

  attr :on_retry, :any,
    default: nil,
    doc: "Event name or `%JS{}` of the \"Try again\" button. Without it there is no button."

  attr :target, :any, default: nil, doc: "`phx-target` for `on_retry`."
  attr :class, :any, default: nil
  attr :rest, :global

  def list_error(assigns) do
    ~H"""
    <div
      role="alert"
      data-slot="list-error"
      class={cn(["flex flex-wrap items-center gap-3 p-4 text-sm whitespace-normal", @class])}
      {@rest}
    >
      <.icon name="circle-alert" class="text-destructive" />
      <p class="min-w-0 flex-1">
        {@message || dgettext("moja_ui", "Could not load. Check the connection and try again.")}
      </p>
      <.button :if={@on_retry} variant="outline" size="sm" phx-click={@on_retry} phx-target={@target}>
        {dgettext("moja_ui", "Try again")}
      </.button>
    </div>
    """
  end

  @doc "The rows are loading: placeholder rows and a hidden \"Loading\"."
  attr :rows, :integer, default: 5, doc: "How many placeholder rows."
  attr :cols, :integer, default: 4, doc: "Placeholder lines per row. A narrow screen shows two."

  attr :label, :string,
    default: nil,
    doc: "The hidden text. Defaults to the translated \"Loading\"."

  attr :class, :any, default: nil
  attr :rest, :global

  def list_skeleton(assigns) do
    assigns = assign(assigns, :widths, @widths)

    ~H"""
    <div
      role="status"
      data-slot="list-skeleton"
      class={cn(["divide-y divide-border", @class])}
      {@rest}
    >
      <span class="sr-only">{@label || dgettext("moja_ui", "Loading")}</span>
      <div
        :for={row <- 1..@rows//1}
        data-slot="list-skeleton-row"
        class="flex h-12 items-center justify-between gap-6 px-4"
      >
        <.skeleton
          :for={col <- 1..@cols//1}
          class={[
            "h-4",
            Enum.at(@widths, rem(row + col - 2, length(@widths))),
            col > 2 && "max-sm:hidden"
          ]}
        />
      </div>
    </div>
    """
  end
end
