defmodule MojaUI.Components.DateRangeFilter do
  @moduledoc """
  A date range for a page's figures and charts, as one toolbar row.

  Class C, through the `select` and `date_picker` it is built on
  (`import "moja_ui/select"` and `import "moja_ui/date_picker"`).

  A preset select (This month, Last month, ..., Custom), the from and to pickers
  while the preset is `custom`, and the dates the range works out to in `summary`.
  The row is a `toolbar`: every change sends `on_change` with

      %{"date_range" => %{"range" => preset, "from" => iso, "to" => iso}}

  (`from` and `to` only while Custom is chosen), for the page to turn into the next
  URL. The range lives in the URL, not here.

      <.date_range_filter id="overview-range" preset="last_month" from={~D[2026-09-01]}
        to={~D[2026-09-30]} summary="September 2026" on_change="date_range"
        options={[{"This month", "this_month"}, {"Last month", "last_month"}, {"Custom", "custom"}]} />

  ## Keyboard

  Pattern: none

  No keys of its own. The select and the date pickers follow their own keys.
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Toolbar, only: [toolbar: 1]
  import MojaUI.Components.Select, only: [select: 1]
  import MojaUI.Components.DatePicker, only: [date_picker: 1]

  @moja_ui_name "date_range_filter"

  attr :id, :string, required: true

  attr :preset, :string,
    required: true,
    doc: ~s|The chosen preset's value. `"custom"` shows the pickers.|

  attr :from, :any, required: true, doc: "The first day, a `Date` or an ISO string."
  attr :to, :any, required: true, doc: "The last day, a `Date` or an ISO string."
  attr :options, :list, required: true, doc: "`{label, value}` presets, `custom` among them."

  attr :summary, :string,
    default: nil,
    doc: "The range in words, shown after the controls."

  attr :on_change, :string,
    default: "date_range",
    doc: "The `phx-change` and `phx-submit` event name."

  attr :target, :any, default: nil, doc: "`phx-target` for the event."

  attr :label, :string,
    default: nil,
    doc: ~s(The preset select's name. Defaults to the translated "Date range".)

  attr :class, :any, default: nil

  def date_range_filter(assigns) do
    ~H"""
    <.toolbar
      for={to_form(%{}, as: :date_range)}
      id={@id}
      class={cn(["items-center", @class])}
      phx-change={@on_change}
      phx-submit={@on_change}
      phx-target={@target}
    >
      <div class="w-44">
        <.select
          id={"#{@id}-preset"}
          name="date_range[range]"
          value={@preset}
          options={@options}
          label={@label || dgettext("moja_ui", "Date range")}
        />
      </div>
      <%= if @preset == "custom" do %>
        <.date_picker
          id={"#{@id}-from"}
          name="date_range[from]"
          value={@from}
          max={@to}
          label={dgettext("moja_ui", "From")}
          class="w-48"
        />
        <span class="self-center text-sm text-muted-foreground">
          {dgettext("moja_ui", "to")}
        </span>
        <.date_picker
          id={"#{@id}-to"}
          name="date_range[to]"
          value={@to}
          min={@from}
          label={dgettext("moja_ui", "To")}
          class="w-48"
        />
      <% end %>
      <span
        :if={@summary}
        id={"#{@id}-summary"}
        class="self-center text-sm text-muted-foreground tabular-nums"
      >
        {@summary}
      </span>
    </.toolbar>
    """
  end
end
