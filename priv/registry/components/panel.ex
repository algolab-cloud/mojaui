defmodule MojaUI.Components.Panel do
  @moduledoc """
  A section of a page with a header, a body and a footer, with a box around it or without.

  Markup only, no JavaScript. `panel/1` is the section; `band/1` is a label with
  a rule; `facts/1` is a list of labels and values. `frame/1` and its parts are
  a muted shell that holds panels as inset boxes.

      <.panel>
        <:header title="December estimate" description="Up to 2 Dec">
          <.button size="sm">Details</.button>
        </:header>
        <.facts>
          <:row label="Plan">TZS 350,000</:row>
          <:row label="Total">TZS 413,142</:row>
        </.facts>
        <:footer>Prices include VAT.</:footer>
      </.panel>

  `<.facts layout="columns">` sets each label above its value, in as many columns as fit:
  for a record with many short values.

  `framed` (default `true`) draws the box: a border, the card colour and a
  `rounded-xl` corner. With `framed={false}` the panel is open: no box, only a rule
  under the header and over the footer, so a page can keep few boxed cards. It works
  the same inside a `frame_panel`, or on the bare page.

  The title is an `h2`; `heading` sets another level so the page keeps its outline.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "panel"

  @doc "A section with an optional header and footer."
  attr :framed, :boolean,
    default: true,
    doc: "Draws the box: border, card colour and `rounded-xl`. `false` is the open layout."

  attr :flush, :boolean,
    default: false,
    doc: "No padding around the body, for a table or a list that fills the panel."

  attr :heading, :string,
    default: "h2",
    values: ~w(h2 h3 h4 h5 h6),
    doc: "The element of the header title."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :header,
    doc: "The title and description are attributes; the slot content is the actions at the end." do
    attr :title, :string
    attr :description, :string
  end

  slot :inner_block, required: true
  slot :footer

  def panel(assigns) do
    ~H"""
    <section
      data-slot="panel"
      data-framed={to_string(@framed)}
      class={
        cn([
          "min-w-0",
          @framed && "overflow-hidden rounded-xl border bg-card text-card-foreground",
          @class
        ])
      }
      {@rest}
    >
      <div
        :for={header <- @header}
        data-slot="panel-header"
        class={
          cn([
            "flex items-center justify-between gap-3 border-b py-3.5",
            (@framed && "px-5") || "pt-0"
          ])
        }
      >
        <div class="min-w-0">
          <.dynamic_tag tag_name={@heading} class="text-sm font-semibold">
            {header[:title]}
          </.dynamic_tag>
          <p :if={header[:description]} class="mt-0.5 text-xs text-muted-foreground">
            {header[:description]}
          </p>
        </div>
        <div :if={header[:inner_block]} class="flex shrink-0 items-center gap-2">
          {render_slot(header)}
        </div>
      </div>
      <div
        data-slot="panel-body"
        class={cn([!@flush && ((@framed && "p-5") || (@header != [] && "pt-4"))])}
      >
        {render_slot(@inner_block)}
      </div>
      <div
        :for={footer <- @footer}
        data-slot="panel-footer"
        class={
          cn([
            "flex items-center justify-between gap-3 border-t py-2.5 text-xs text-muted-foreground",
            @framed && "px-5"
          ])
        }
      >
        {render_slot(footer)}
      </div>
    </section>
    """
  end

  @doc "An uppercase label followed by a rule, and an optional note at the end."
  attr :title, :string, required: true
  attr :note, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global

  def band(assigns) do
    ~H"""
    <div
      data-slot="band"
      class={
        cn([
          "flex min-w-0 items-center gap-3 font-mono text-xs tracking-widest text-muted-foreground uppercase",
          @class
        ])
      }
      {@rest}
    >
      <b class="font-semibold whitespace-nowrap text-foreground">{@title}</b>
      <span aria-hidden="true" class="flex-1 border-t"></span>
      <span :if={@note} class="min-w-0 truncate whitespace-nowrap">{@note}</span>
    </div>
    """
  end

  @facts [
    base: "text-sm",
    variants: [
      layout: %{
        "rows" => "",
        "columns" =>
          "grid grid-cols-[repeat(auto-fill,minmax(min(100%,9rem),1fr))] gap-x-6 gap-y-4"
      }
    ],
    defaults: [layout: "rows"]
  ]

  @doc "A definition list: the label at the start and the value at the end, or in columns."
  attr :layout, :string,
    default: "rows",
    values: ~w(rows columns),
    doc: "`columns` sets each label above its value, in as many columns as fit."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :row, required: true, doc: "One label and value. The slot content is the value." do
    attr :label, :string, required: true
  end

  def facts(assigns) do
    assigns = assign(assigns, :styles, @facts)

    ~H"""
    <dl data-slot="facts" class={cn([variants(@styles, %{layout: @layout}), @class])} {@rest}>
      <div
        :for={row <- @row}
        class={
          if(@layout == "columns",
            do: "grid min-w-0 content-start gap-1",
            else: "flex justify-between gap-4 py-2.5 not-first:border-t"
          )
        }
      >
        <dt class="flex-none text-muted-foreground">{row.label}</dt>
        <dd class={["min-w-0", @layout == "rows" && "text-end"]}>{render_slot(row)}</dd>
      </div>
    </dl>
    """
  end

  @doc "A muted shell that holds `frame_panel` boxes between a header and a footer."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def frame(assigns) do
    ~H"""
    <div
      data-slot="frame"
      class={
        cn([
          "relative flex flex-col overflow-hidden rounded-xl border bg-muted/70 text-card-foreground",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc "A box inside a frame, with the shell showing around it."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def frame_panel(assigns) do
    ~H"""
    <div
      data-slot="frame-panel"
      class={cn(["mx-2 rounded-md border bg-background p-5 first:mt-2 last:mb-2", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc "The header band of a frame."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def frame_header(assigns) do
    ~H"""
    <header data-slot="frame-header" class={cn(["flex flex-col px-5 py-4", @class])} {@rest}>
      {render_slot(@inner_block)}
    </header>
    """
  end

  @doc "The title in a frame header."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def frame_title(assigns) do
    ~H"""
    <div data-slot="frame-title" class={cn(["text-sm font-semibold", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc "The line under the title in a frame header."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def frame_description(assigns) do
    ~H"""
    <div
      data-slot="frame-description"
      class={cn(["text-sm text-muted-foreground", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc "The footer band of a frame."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def frame_footer(assigns) do
    ~H"""
    <footer data-slot="frame-footer" class={cn(["px-5 py-4", @class])} {@rest}>
      {render_slot(@inner_block)}
    </footer>
    """
  end
end
