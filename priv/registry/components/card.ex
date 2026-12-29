defmodule MojaUI.Components.Card do
  @moduledoc """
  A bordered surface that groups related content.

  Markup only, no JavaScript, apart from `hover="light"`. Seven parts, as in shadcn/ui new-york v4:
  `card/1`, `card_header/1`, `card_title/1`, `card_description/1`,
  `card_action/1`, `card_content/1` and `card_footer/1`. Use the ones you need.

      <.card class="w-96">
        <.card_header>
          <.card_title>Balance</.card_title>
          <.card_description>Outstanding on the account</.card_description>
          <.card_action><.button variant="link">Details</.button></.card_action>
        </.card_header>
        <.card_content>TZS 1,240,000</.card_content>
        <.card_footer class="gap-2">
          <.button>Pay</.button>
          <.button variant="outline">Statement</.button>
        </.card_footer>
      </.card>

  `card_action` sits at the end of the header, beside the title and the
  description. A card is `rounded-xl` with a border and `shadow-sm`.

  `variant` changes the surface: `outline` has no shadow, `muted` is a quiet fill
  with no line, and `frame` is a muted tray in which every `card_content` is a
  raised panel, with the header and the footer on the tray:

      <.card variant="frame">
        <.card_header><.card_title>Plan</.card_title></.card_header>
        <.card_content>First panel</.card_content>
        <.card_content>Second panel</.card_content>
      </.card>

  `hover` lets the card move under the pointer, and the same with the keyboard focus in it:
  `lift` raises it a little, and `light` lets a soft light follow the pointer. `light` has a
  small script and needs an `id`. A card with `overflow-hidden` should not lift: clip the
  picture in it.

      <.card id="order-1042" hover="light">…</.card>

  `tone` outlines a card that stands out, such as one you suggest: `primary`,
  `success` or `destructive`. Say why in words too. `animate` lets the card come in
  when it first shows, for one that is added while the person looks.

  ## A card that is a link

  Give `card_title` a `navigate`, `patch` or `href` and its link covers the whole
  card. With `interactive` the card answers the pointer: its line and its shadow
  grow a little stronger. It stays where it is.

      <.card interactive>
        <.card_header>
          <.card_title navigate="/orders/1042">Order 1042</.card_title>
          <.card_action><.button size="sm">Track</.button></.card_action>
        </.card_header>
      </.card>

  Buttons in `card_action` and `card_footer` stay above that link. A control elsewhere in
  the card needs `class="relative z-10"`.

  A `card_content` with `class="p-0"` lets a list or a table fill its panel.

  One variable, `--card-spacing`, is the space above, below, between and beside
  the parts: 1.5rem, or 1rem with `size="sm"` (1rem and 0.75rem in a `frame`). Set your own with
  `class="[--card-spacing:1.25rem]"`. A part you add yourself lines up with
  `px-(--card-spacing)`, and `-mx-(--card-spacing)` takes something inside a part
  to the card's edges.

  The title is a `div`, as in shadcn. Where a heading level matters to the page,
  give it one: `<.card_title role="heading" aria-level="2">`.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "card"

  # `frame` is adapted from ReUI's Frame (MIT, see THIRD_PARTY_NOTICES.md). The two
  # `-y` variables are set on every card, so a card inside a frame is not framed.
  @plain "[--card-bar-y:0px] [--card-panel-y:0px]"
  @surfaces %{
    "default" => "border shadow-sm " <> @plain,
    "outline" => "border " <> @plain,
    "muted" => "border border-transparent bg-muted/50 " <> @plain,
    "frame" =>
      "border gap-1 bg-muted/50 p-1 [--card-bar-y:0.5rem] [--card-panel-y:var(--card-spacing)] " <>
        "*:data-[slot=card-content]:grow *:data-[slot=card-content]:rounded-lg *:data-[slot=card-content]:border " <>
        "*:data-[slot=card-content]:bg-card *:data-[slot=card-content]:shadow-xs"
  }

  attr :variant, :string,
    default: "default",
    values: ~w(default outline muted frame),
    doc: "The surface. `frame`: a muted tray with every `card_content` as a raised panel."

  # Colour and shadow only. Movement is the option `hover`.
  @interactive "transition-[border-color,box-shadow,background-color] " <>
                 "duration-(--motion-base) ease-enter hover:border-foreground/25 hover:shadow-md " <>
                 "has-[[data-slot=card-link]:focus-visible]:border-foreground/25"

  # The link of the title covers the card, and the buttons stay above it.
  @covered "relative [&_[data-slot=card-action]]:relative [&_[data-slot=card-action]]:z-10 " <>
             "*:data-[slot=card-footer]:*:relative *:data-[slot=card-footer]:*:z-10"

  # The movement itself is `data-hover` in `moja_ui.css`.
  @hovers %{
    "none" => nil,
    "lift" =>
      "transition-[translate,border-color,box-shadow,background-color] duration-(--motion-base) " <>
        "ease-enter hover:shadow-lg has-[:focus-visible]:shadow-lg",
    "light" => "isolate"
  }

  @tones %{
    "none" => nil,
    "primary" => "border-primary/60 ring-1 ring-primary/20",
    "success" => "border-success/60 ring-1 ring-success/20",
    "destructive" => "border-destructive/60 ring-1 ring-destructive/20"
  }

  attr :tone, :string,
    default: "none",
    values: ~w(none primary success destructive),
    doc: "Outlines a card that stands out from its neighbours."

  attr :interactive, :boolean,
    default: false,
    doc: "The line and the shadow answer the pointer. For a card whose title is a link."

  attr :hover, :string,
    default: "none",
    values: ~w(none lift light),
    doc: "Movement under the pointer and with the keyboard focus. `light` needs an `id`."

  attr :id, :string, default: nil, doc: "Needed by `hover=\"light\"`."

  attr :animate, :boolean, default: false, doc: "The card comes in when it first shows."

  attr :size, :string,
    default: "default",
    values: ~w(default sm),
    doc: "`sm`: less space and a smaller title, for a dense page."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card(%{hover: "light", id: nil}),
    do: raise(ArgumentError, "<.card hover=\"light\"> needs an `id`, for its script")

  def card(assigns) do
    assigns =
      assign(assigns, :surface, [
        surface(assigns.variant),
        tone(assigns.tone),
        (assigns.interactive or assigns.hover != "none") && @covered,
        assigns.interactive && @interactive,
        hover(assigns.hover),
        assigns.animate && "animate-enter"
      ])
      |> assign(:hover, assigns.hover != "none" && assigns.hover)

    assigns =
      assign(
        assigns,
        :classes,
        cn([
          "group/card flex flex-col gap-[var(--card-spacing)] rounded-xl bg-card " <>
            "py-[var(--card-spacing)] text-card-foreground",
          spacing(assigns.variant, assigns.size),
          assigns.surface,
          assigns.class
        ])
      )

    surface_markup(assigns)
  end

  defp surface_markup(%{hover: "light"} = assigns) do
    ~H"""
    <div
      id={@id}
      data-slot="card"
      data-variant={@variant}
      data-size={@size}
      data-hover="light"
      phx-hook=".Light"
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Light">
      // Where the pointer is on the card, for the light that `moja_ui.css` draws there.
      export default {
        mounted() {
          this.place = () => {
            this.frame = 0
            this.el.style.setProperty("--light-x", `${this.x}px`)
            this.el.style.setProperty("--light-y", `${this.y}px`)
          }
          this.move = e => {
            if (e.pointerType === "touch") return
            const box = this.el.getBoundingClientRect()
            this.x = Math.round(e.clientX - box.left)
            this.y = Math.round(e.clientY - box.top)
            this.frame ||= requestAnimationFrame(this.place)
          }
          this.el.addEventListener("pointermove", this.move)
          this.el.addEventListener("pointerenter", this.move)
        },
        // A patch writes the server's attributes back.
        updated() {
          if (this.x !== undefined) this.place()
        },
        destroyed() {
          cancelAnimationFrame(this.frame)
        },
      }
    </script>
    """
  end

  defp surface_markup(assigns) do
    ~H"""
    <div
      id={@id}
      data-slot="card"
      data-variant={@variant}
      data-size={@size}
      data-hover={@hover}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  defp hover(hover) do
    case @hovers do
      %{^hover => class} ->
        class

      _ ->
        raise ArgumentError,
              "<.card> has no hover #{inspect(hover)}; use one of #{inspect(Map.keys(@hovers))}"
    end
  end

  defp surface(variant) do
    Map.get(@surfaces, variant) ||
      raise ArgumentError,
            "<.card> has no variant #{inspect(variant)}; use one of #{inspect(Map.keys(@surfaces))}"
  end

  defp tone(tone) do
    case @tones do
      %{^tone => class} ->
        class

      _ ->
        raise ArgumentError,
              "<.card> has no tone #{inspect(tone)}; use one of #{inspect(Map.keys(@tones))}"
    end
  end

  defp spacing("frame", "sm"), do: "[--card-spacing:0.75rem]"
  defp spacing("frame", _size), do: "[--card-spacing:1rem]"
  defp spacing(_variant, "sm"), do: "[--card-spacing:1rem]"
  defp spacing(_variant, _size), do: "[--card-spacing:1.5rem]"

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card_header(assigns) do
    ~H"""
    <div
      data-slot="card-header"
      class={
        cn([
          "@container/card-header grid auto-rows-min grid-rows-[auto_auto] items-start gap-2 px-[var(--card-spacing)] py-[var(--card-bar-y)] " <>
            "has-data-[slot=card-action]:grid-cols-[1fr_auto] [.border-b]:pb-[var(--card-spacing)]",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :navigate, :string, default: nil, doc: "The title links to a new LiveView."
  attr :patch, :string, default: nil, doc: "The title patches the current LiveView."
  attr :href, :string, default: nil, doc: "The title is a plain link."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card_title(assigns) do
    link = for key <- [:navigate, :patch, :href], to = assigns[key], do: {key, to}
    assigns = assign(assigns, :link, link)

    ~H"""
    <div
      data-slot="card-title"
      class={cn(["leading-none font-semibold group-data-[size=sm]/card:text-sm", @class])}
      {@rest}
    >
      <%= if @link == [] do %>
        {render_slot(@inner_block)}
      <% else %>
        <.link {@link} data-slot="card-link" class="after:absolute after:inset-0">
          {render_slot(@inner_block)}
        </.link>
      <% end %>
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card_description(assigns) do
    ~H"""
    <div data-slot="card-description" class={cn(["text-sm text-muted-foreground", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card_action(assigns) do
    ~H"""
    <div
      data-slot="card-action"
      class={cn(["col-start-2 row-span-2 row-start-1 self-start justify-self-end", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card_content(assigns) do
    ~H"""
    <div
      data-slot="card-content"
      class={cn(["px-[var(--card-spacing)] py-[var(--card-panel-y)]", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def card_footer(assigns) do
    ~H"""
    <div
      data-slot="card-footer"
      class={
        cn([
          "flex items-center px-[var(--card-spacing)] py-[var(--card-bar-y)] [.border-t]:pt-[var(--card-spacing)]",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end
end
