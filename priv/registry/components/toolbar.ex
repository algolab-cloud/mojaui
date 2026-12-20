defmodule MojaUI.Components.Toolbar do
  @moduledoc """
  A one-row form for filtering a list or a report.

  Class A: markup only. The optional "more filters" window is a `dialog`, so a
  page that uses it needs `import "moja_ui/dialog"`.

  The row shows no visible field labels: a placeholder or a select's own text says
  enough, and every control keeps an accessible name. The controls and the buttons
  sit on one bottom-aligned line that wraps on a phone. Forms in a dialog, a sheet
  or on a record page keep their visible labels and do not use this component.

      <.toolbar for={@filter_form} id="account-filters" phx-change="filter" active={@filtered?}>
        <.toolbar_search name="filters[q]" value={@q} label="Search accounts" />
        <.select id="status" field={@filter_form[:status]} label="Status" options={@statuses} />
        <:range><.range_buttons ... /></:range>
        <:actions><.button variant="outline">Export</.button></:actions>
      </.toolbar>

  Extras: `:range` (a group such as Today, 7D, 30D after the filters), `active`
  (while any filter is set, a "Clear filters" button sends `on_clear`), `:actions`
  (buttons pushed to the end of the row) and `:more`: filters that do not fit the
  row. They open in a `dialog` from a "Filters" button, inside the same form, so a
  change there filters at once like one in the row; `more_count` is shown on the
  button.

  `toolbar_search/1` is the search field: a magnifier, the field and, once it has
  text, a button that sends `on_clear`.

  ## Keyboard

  Pattern: none

  No keys of its own. `Tab` moves between the controls; the "Filters" window
  follows the `dialog` keys.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]

  import MojaUI.Components.Dialog,
    only: [
      dialog: 1,
      dialog_trigger: 1,
      dialog_content: 1,
      dialog_header: 1,
      dialog_title: 1,
      dialog_footer: 1,
      dialog_close: 1
    ]

  alias Phoenix.LiveView.JS

  @moja_ui_name "toolbar"

  # The search field whose clear button has the focus.
  @focused_clear "[data-slot=toolbar-search]:has(> [data-slot=toolbar-search-clear]:focus)"

  @doc "The form that holds the row."
  attr :for, :any, required: true, doc: "The form data, as for `Phoenix.Component.form/1`."
  attr :id, :string, required: true, doc: "The form's id. The parts derive their ids from it."

  attr :active, :boolean,
    default: false,
    doc: "Whether any filter is set. The Clear filters button shows only then."

  attr :more_count, :integer,
    default: 0,
    doc: "How many of the `:more` filters are set, shown on the Filters button."

  attr :on_clear, :any,
    default: nil,
    doc: "Event name or `%JS{}` sent by the Clear filters button."

  attr :clear_label, :string,
    default: nil,
    doc: ~s(The Clear filters button. Defaults to the translated "Clear filters".)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_clear`."
  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(action method multipart as csrf_token errors phx-change phx-submit phx-target),
    doc: "Spread on the form: `phx-change`, and `phx-submit`, which defaults to the same event."

  slot :inner_block, required: true, doc: "The filters. Gets the form."
  slot :range, doc: "A group of range buttons after the filters."
  slot :actions, doc: "Buttons at the end of the row."

  slot :more,
    doc: "Filters that do not fit the row. They open in a dialog. Gets the form."

  def toolbar(assigns) do
    assigns =
      assigns
      |> assign(:more_id, assigns.id <> "-more")
      |> update(:rest, &submit_like_change/1)

    ~H"""
    <.form
      :let={f}
      for={@for}
      id={@id}
      data-slot="toolbar"
      class={cn(["flex flex-wrap items-end gap-2", @class])}
      {@rest}
    >
      <div
        :if={@more != []}
        class="flex min-w-0 grow basis-48 flex-wrap items-end gap-2 *:first:min-w-0 *:first:grow *:first:basis-48 sm:*:first:max-w-72"
      >
        {render_slot(@inner_block, f)}
      </div>
      <%= if @more == [] do %>
        {render_slot(@inner_block, f)}
      <% end %>
      <.dialog :if={@more != []} id={@more_id}>
        <.dialog_trigger for={@more_id} variant="outline" data-slot="toolbar-more" class="shrink-0">
          {dgettext("moja_ui", "Filters")}
          <span
            :if={@more_count > 0}
            data-more-count
            class="inline-flex min-w-5 items-center justify-center rounded-md bg-primary px-1.5 text-xs font-semibold text-primary-foreground tabular-nums"
          >
            {@more_count}
          </span>
        </.dialog_trigger>
        <.dialog_content for={@more_id}>
          <.dialog_header>
            <.dialog_title for={@more_id}>{dgettext("moja_ui", "More filters")}</.dialog_title>
          </.dialog_header>
          <div class="grid gap-4 sm:grid-cols-2">{render_slot(@more, f)}</div>
          <.dialog_footer>
            <.dialog_close for={@more_id}>
              <.button id={@id <> "-more-done"}>{dgettext("moja_ui", "Show results")}</.button>
            </.dialog_close>
          </.dialog_footer>
        </.dialog_content>
      </.dialog>
      <div :if={@range != []} data-slot="toolbar-range" class="inline-flex gap-1">
        {render_slot(@range)}
      </div>
      <.button
        :if={@active}
        id={@id <> "-clear"}
        type="button"
        variant="outline"
        class="shrink-0"
        phx-click={@on_clear}
        phx-target={@target}
        data-toolbar-clear
      >
        <.icon name="x" /> {@clear_label || dgettext("moja_ui", "Clear filters")}
      </.button>
      <div
        :if={@actions != []}
        data-slot="toolbar-actions"
        class="ms-auto flex shrink-0 items-center gap-2"
      >
        {render_slot(@actions)}
      </div>
    </.form>
    """
  end

  # Enter in a form with `phx-change` and no `phx-submit` makes the browser send the
  # form and load the page again, so Enter filters like a change does.
  defp submit_like_change(%{"phx-change": event} = rest),
    do: Map.put_new(rest, :"phx-submit", event)

  defp submit_like_change(rest), do: rest

  @doc """
  The search field of a toolbar: a magnifier, a text field and, once the field has
  text, a button that sends `on_clear`.
  """
  attr :id, :string, default: nil
  attr :name, :string, required: true
  attr :value, :string, default: ""

  attr :label, :string,
    required: true,
    doc: "The accessible name. The field shows no label of its own."

  attr :placeholder, :string, default: nil

  attr :on_clear, :any,
    default: nil,
    doc: "Event name or `%JS{}` sent by the clear button."

  attr :clear_label, :string,
    default: nil,
    doc: ~s(The clear button's name. Defaults to the translated "Clear search".)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_clear`."
  attr :class, :any, default: nil, doc: "Merged onto the wrapper."
  attr :rest, :global, include: ~w(phx-debounce phx-throttle autocomplete)

  def toolbar_search(assigns) do
    assigns = assign(assigns, :focused_clear, @focused_clear)

    ~H"""
    <div
      data-slot="toolbar-search"
      class={cn(["relative w-full min-w-0 sm:w-72 sm:max-w-full", @class])}
    >
      <.icon
        name="search"
        class="pointer-events-none absolute start-3 top-1/2 -translate-y-1/2 text-muted-foreground"
      />
      <.input
        type="search"
        id={@id}
        name={@name}
        value={@value}
        placeholder={@placeholder}
        aria-label={@label}
        class="ps-9 pe-9 [&::-webkit-search-cancel-button]:appearance-none"
        {@rest}
      />
      <button
        :if={@value not in [nil, ""]}
        type="button"
        data-slot="toolbar-search-clear"
        aria-label={@clear_label || dgettext("moja_ui", "Clear search")}
        phx-click={clear_search(@on_clear)}
        phx-target={@target}
        phx-remove={JS.focus_first(to: @focused_clear)}
        class="absolute end-1.5 top-1/2 grid size-6 -translate-y-1/2 place-items-center rounded-md text-muted-foreground hover:bg-accent hover:text-foreground"
      >
        <.icon name="x" class="size-3.5" />
      </button>
    </div>
    """
  end

  # The button takes the focus when it is pressed (Safari does not give it to a
  # clicked button), so `phx-remove` can tell that the focus would be lost. When
  # the button goes for another reason, the focus stays where the person is.
  defp clear_search(nil), do: nil
  defp clear_search(%JS{} = js), do: JS.focus(js)
  defp clear_search(event), do: event |> JS.push() |> JS.focus()
end
