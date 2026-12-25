defmodule MojaUI.Components.Drawer do
  @moduledoc """
  A sheet that slides in from an edge of the screen and can be dragged away.

  Class C: UI SDK's drawer (`import "moja_ui/drawer"`). Strategy: attrs, so
  forms, streams and server updates inside it work while it is open
  (`docs/decisions/M0-01-container-strategy.md`).

      <.drawer id="goal" open={@editing} on_open_change="editing">
        <.drawer_trigger for="goal" variant="outline">Set a goal</.drawer_trigger>
        <.drawer_content for="goal">
          <.drawer_header>
            <.drawer_title for="goal">Move goal</.drawer_title>
            <.drawer_description for="goal">Set your daily goal.</.drawer_description>
          </.drawer_header>
          …
          <.drawer_footer>
            <.button phx-click="save">Submit</.button>
            <.drawer_close for="goal"><.button variant="outline">Cancel</.button></.drawer_close>
          </.drawer_footer>
        </.drawer_content>
      </.drawer>

  From the bottom, the default, it is as wide as the page, rounded at the top
  (`rounded-t-lg`), at most 80% of the screen tall, with a handle bar at the
  top. The bar only shows that the sheet can be dragged; it is not a control.

  ## Sides and sizes

  `side` is `bottom`, `top`, `start`, `end`, `left` or `right`; `start` and
  `end` follow the page's direction. A drawer from the top or the bottom is as
  tall as its content; one from a side is as tall as the page and `w-3/4`, at
  most `sm:max-w-sm`. It is dragged back towards its own edge. `size` on
  `drawer_content` makes it smaller or larger: `sm`, `default`, `lg`, `full`.

  ## Resting heights

  `snap_points` are the places the drawer can rest at, the smallest first: a
  part of the screen up to `1`, pixels above it, or `"20rem"`, `"50%"`,
  `"content"`. It opens at `snap_point`, or else at the first. Give the content
  `size="full"`, since it cannot rest higher than it is tall, and
  `handle="button"`: the handle is then a button, so that the height can be
  changed without dragging.

      <.drawer id="places" snap_points={[0.4, 0.7, 1]} on_snap_change="height">
        …
        <.drawer_content for="places" size="full" handle="button">

  `on_snap_change` receives `%{"id" => "places", "value" => "0.7"}` when the
  person moves it. The server moves it by changing `snap_point`, and hears
  nothing back.

  ## A dialog on a wide screen

  With `desktop="dialog"` the same drawer is a dialog in the middle from 768 px
  up, and a bottom sheet on a phone. It is one element with one form, so
  nothing typed is lost when the window changes its width. The dialog is not
  dragged and has no handle.

  ## Inside one another

  A drawer inside the content of another opens above it; the one below steps
  back. `Escape` and a press on the overlay close only the upper one, and
  closing the lower one closes both.

  Every part takes `for`, the `id` of its `drawer`, and derives its own id from
  it (`goal-content`, `goal-title`…), because UI SDK needs a stable
  server-rendered `id` on every part. The content sits in a viewport rendered
  on the server (`goal-viewport`); UI SDK would insert one of its own
  otherwise, and the next patch would pull the content out of it.

  `drawer_title` is required inside `drawer_content`: UI SDK points the
  content's `aria-labelledby` at it. `drawer_description` becomes
  `aria-describedby`.

  ## Opening and closing

  - The person opens it with the trigger, and closes it with Escape, a press on
    the overlay, a drag downwards or a `drawer_close`.
  - The server owns `open`. Changing it opens or closes the drawer without an
    event coming back. `MojaUI.JS.open("#goal")` and `MojaUI.JS.close("#goal")`
    do the same in the browser only.
  - When the person opens or closes it, `on_open_change` receives
    `%{"id" => "goal", "open" => false}`.
  - `dismissible={false}` leaves only `drawer_close` and the server to close it.

  ## Keyboard

  Pattern: Dialog (Modal)

  | Key | Action |
  |---|---|
  | `Tab` | Moves focus to the next focusable element inside the drawer; from the last one, to the first |
  | `Shift + Tab` | Moves focus to the previous focusable element inside the drawer; from the first one, to the last |
  | `Escape` | Closes the drawer and returns focus to the trigger |
  | `Enter`, `Space` | On the handle button, moves the drawer to its next resting height, and from the largest to the smallest |
  | `Arrow Up`, `Arrow Down` | On the handle button of a drawer from the top or the bottom, moves it one resting height up or down |
  | `Arrow Left`, `Arrow Right` | On the handle button of a drawer from a side, moves it one resting width |
  | `Home`, `End` | On the handle button, moves the drawer to its smallest or largest resting height |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.SDK, only: [sdk_root: 1]

  @moja_ui_name "drawer"
  @default_size MojaUI.default(:size, "default")

  # Class strings of the shadcn/ui new-york v4 `drawer` registry item, in
  # order. Changed on purpose:
  # - The `bottom` direction's classes carry no variant, so that `class` can
  #   replace them; the other sides override them by `data-side`, which UI SDK
  #   writes with `start` and `end` resolved.
  # - A drawer from the top has a handle too, at its lower edge.
  # - `transform` (not `scale`) steps a drawer back while another is open above
  #   it; `translate` is UI SDK's.
  # - UI SDK places and slides the sheet (the viewport and the content's
  #   `translate`), so `fixed inset-x-0 bottom-0` is gone; it fades instead of
  #   sliding under reduced motion.
  # - The viewport classes repeat what UI SDK sets on it once it runs.
  # - `md:text-left` is `md:text-start`.
  # - The optional close button in the corner is `dialog`'s, with D7 focus.
  @overlay "fixed inset-0 z-50 bg-black/50"

  @viewport "fixed inset-0 z-50 flex flex-col justify-end pointer-events-none " <>
              "data-[side=top]:justify-start data-[side=left]:flex-row " <>
              "data-[side=left]:justify-start data-[side=right]:flex-row " <>
              "*:pointer-events-auto"

  @content "group/drawer-content relative flex w-full flex-col bg-background " <>
             "rounded-t-lg border-t " <>
             "[--step:calc(var(--drawer-stack,0)*-1rem)] " <>
             "[transform:translateY(var(--step))_scale(calc(1-var(--drawer-stack,0)*0.04))] " <>
             "data-[side=top]:rounded-t-none data-[side=top]:rounded-b-lg " <>
             "data-[side=top]:border-t-0 data-[side=top]:border-b " <>
             "data-[side=top]:[--step:calc(var(--drawer-stack,0)*1rem)] " <>
             "data-[side=left]:mt-0 data-[side=left]:h-full data-[side=left]:max-h-none " <>
             "data-[side=left]:rounded-none data-[side=left]:border-t-0 " <>
             "data-[side=left]:border-r " <>
             "data-[side=left]:[--step:calc(var(--drawer-stack,0)*1rem)] " <>
             "data-[side=left]:[transform:translateX(var(--step))] " <>
             "data-[side=right]:mt-0 data-[side=right]:h-full data-[side=right]:max-h-none " <>
             "data-[side=right]:rounded-none data-[side=right]:border-t-0 " <>
             "data-[side=right]:border-l " <>
             "data-[side=right]:[transform:translateX(var(--step))]"

  # The dialog form fades and grows with `--drawer-progress`, which UI SDK
  # animates on the content, and never slides.
  @dialog "md:[[data-moja-desktop=dialog]>*>&]:m-auto " <>
            "md:[[data-moja-desktop=dialog]>*>&]:w-[calc(100%-2rem)] " <>
            "md:[[data-moja-desktop=dialog]>*>&]:max-h-[85vh] " <>
            "md:[[data-moja-desktop=dialog]>*>&]:rounded-lg " <>
            "md:[[data-moja-desktop=dialog]>*>&]:border " <>
            "md:[[data-moja-desktop=dialog]>*>&]:shadow-lg " <>
            "md:[[data-moja-desktop=dialog]>*>&]:translate-none! " <>
            "md:[[data-moja-desktop=dialog]>*>&]:opacity-(--drawer-progress) " <>
            "md:[[data-moja-desktop=dialog]>*>&]:[transform:scale(calc((0.95+var(--drawer-progress,1)*0.05)*(1-var(--drawer-stack,0)*0.04)))]"

  # `cn` does not merge classes under a `data-[…]` variant, so each size holds
  # all of its own and none is overridden.
  @sizes %{
    "sm" =>
      "mt-24 h-auto max-h-[40vh] data-[side=top]:mt-0 data-[side=top]:mb-24 " <>
        "data-[side=left]:w-3/4 data-[side=left]:sm:max-w-2xs " <>
        "data-[side=right]:w-3/4 data-[side=right]:sm:max-w-2xs " <>
        "md:[[data-moja-desktop=dialog]>*>&]:max-w-sm",
    "default" =>
      "mt-24 h-auto max-h-[80vh] data-[side=top]:mt-0 data-[side=top]:mb-24 " <>
        "data-[side=left]:w-3/4 data-[side=left]:sm:max-w-sm " <>
        "data-[side=right]:w-3/4 data-[side=right]:sm:max-w-sm " <>
        "md:[[data-moja-desktop=dialog]>*>&]:max-w-lg",
    "lg" =>
      "h-auto max-h-[92vh] data-[side=left]:w-11/12 data-[side=left]:sm:max-w-xl " <>
        "data-[side=right]:w-11/12 data-[side=right]:sm:max-w-xl " <>
        "md:[[data-moja-desktop=dialog]>*>&]:max-w-3xl",
    "full" => "h-[calc(100dvh-3rem)] max-h-[100dvh] md:[[data-moja-desktop=dialog]>*>&]:h-[85vh]"
  }

  @handle "mx-auto mt-4 h-2 w-[100px] shrink-0 rounded-full bg-muted " <>
            "group-data-[side=top]/drawer-content:order-last " <>
            "group-data-[side=top]/drawer-content:mt-0 " <>
            "group-data-[side=top]/drawer-content:mb-4 " <>
            "group-data-[side=left]/drawer-content:hidden " <>
            "group-data-[side=right]/drawer-content:hidden " <>
            "md:[[data-moja-desktop=dialog]>*>*>&]:hidden"

  # The bar as a button: the same bar, with a taller area to press.
  @handle_button "group/handle mx-auto flex h-10 w-[100px] shrink-0 cursor-grab touch-none " <>
                   "items-center rounded-md outline-none " <>
                   "focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring " <>
                   "active:cursor-grabbing " <>
                   "group-data-[side=top]/drawer-content:order-last " <>
                   "group-data-[side=left]/drawer-content:hidden " <>
                   "group-data-[side=right]/drawer-content:hidden " <>
                   "md:[[data-moja-desktop=dialog]>*>*>*>&]:hidden"

  @dialog_footer "md:[[data-moja-desktop=dialog]>*>*>&]:flex-row " <>
                   "md:[[data-moja-desktop=dialog]>*>*>&]:justify-end"

  @close "absolute top-4 end-4 rounded-xs opacity-70 transition-opacity hover:opacity-100 " <>
           "disabled:pointer-events-none " <>
           "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4"

  ## Root

  attr :id, :string,
    required: true,
    doc: "The drawer's id. Every part takes it as `for` and derives its own id from it."

  attr :open, :boolean,
    default: false,
    doc: "Whether the drawer is open. The server owns it; changing it sends no event back."

  attr :on_open_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person opens or closes it: `%{"id" => id, "open" => boolean}`.|

  attr :side, :string,
    default: "bottom",
    values: ~w(bottom top start end left right),
    doc: "The edge it comes from. `start` and `end` follow the page's direction."

  attr :desktop, :string,
    default: "drawer",
    values: ~w(drawer dialog),
    doc: "`dialog`: from 768 px up it is a dialog in the middle. For `side=\"bottom\"` only."

  attr :snap_points, :list,
    default: [],
    doc:
      ~s|Where it can rest, the smallest first: `0.5` (a part of the screen), `320` (pixels), `"20rem"`, `"50%"`, `"content"`.|

  attr :snap_point, :any,
    default: nil,
    doc: "The one of `snap_points` it opens at. Changing it moves an open drawer."

  attr :on_snap_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person moves it to another resting place: `%{"id" => id, "value" => "0.5"}`.|

  attr :dismissible, :boolean,
    default: true,
    doc: "Whether Escape, a press on the overlay and dragging close it."

  attr :target, :any, default: nil, doc: "`phx-target` for `on_open_change` and `on_snap_change`."
  attr :class, :any, default: nil, doc: "Merged onto the wrapper, which is `display: contents`."
  attr :rest, :global
  slot :inner_block, required: true

  def drawer(assigns) do
    if assigns.desktop == "dialog" and assigns.side != "bottom" do
      raise ArgumentError,
            ~s|drawer with desktop="dialog" comes from the bottom, so leave out `side`|
    end

    if assigns.desktop == "dialog" and assigns.snap_points != [] do
      raise ArgumentError,
            ~s|drawer with desktop="dialog" has no resting heights, so leave out `snap_points`|
    end

    ~H"""
    <.sdk_root
      id={@id}
      strategy="attrs"
      open={@open}
      on_open_change={@on_open_change}
      on_change={@on_snap_change}
      target={@target}
      class={cn(["contents", @class])}
      {@rest}
    >
      <ui-drawer
        data-moja-el
        id={"#{@id}-drawer"}
        side={@side}
        dismissible={to_string(@dismissible)}
        snap-points={if @snap_points != [], do: Enum.join(@snap_points, ",")}
        snap-point={@snap_point && to_string(@snap_point)}
        driver={@desktop == "dialog" && "pointer"}
        data-moja-desktop={@desktop == "dialog" && "dialog"}
        pending-announcement={dgettext("moja_ui", "Loading")}
        {MojaUI.SDK.part_attrs()}
      >
        {render_slot(@inner_block)}
      </ui-drawer>
    </.sdk_root>
    """
  end

  ## Trigger and close

  attr :for, :string, required: true, doc: "The `id` of the `drawer` this part belongs to."

  attr :variant, :string,
    default: "default",
    doc: "The button's variant, as on `button`: `default`, `outline`, `secondary`, `ghost`…"

  attr :size, :string, default: @default_size, doc: "The button's size, as on `button`."

  attr :label, :string,
    default: nil,
    doc: "The button's name for assistive technology. Required when it shows only an icon."

  attr :class, :any, default: nil, doc: "Merged onto the button."
  attr :rest, :global, doc: "Spread on the button."
  slot :inner_block, required: true, doc: "The button's content."

  # The trigger renders its own button so that it has a server-rendered id
  # (see `dialog_trigger`): focus returns to it after a patch.
  def drawer_trigger(assigns) do
    if String.starts_with?(assigns.size, "icon") and is_nil(assigns.label) do
      raise ArgumentError,
            "drawer_trigger with size #{inspect(assigns.size)} shows only an icon, " <>
              "so it needs a `label` (its accessible name)"
    end

    assigns =
      assign(assigns, :classes, button_variants(variant: assigns.variant, size: assigns.size))

    ~H"""
    <ui-drawer-trigger id={"#{@for}-trigger"} {MojaUI.SDK.part_attrs()}>
      <button
        type="button"
        id={"#{@for}-trigger-button"}
        class={cn([@classes, @class])}
        aria-label={@label}
        {MojaUI.SDK.part_attrs()}
        {@rest}
      >
        {render_slot(@inner_block)}
      </button>
    </ui-drawer-trigger>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `drawer` this part belongs to."

  attr :id, :string,
    default: nil,
    doc: ~s|Defaults to `"<for>-close"`. Give each further `drawer_close` in one drawer its own.|

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "One button (`<.button>` or `<button>`), which closes the drawer."

  def drawer_close(assigns) do
    ~H"""
    <ui-drawer-close id={@id || "#{@for}-close"} class={@class} {wrapper_attrs()} {@rest}>
      {render_slot(@inner_block)}
    </ui-drawer-close>
    """
  end

  ## Content

  attr :for, :string, required: true, doc: "The `id` of the `drawer` this part belongs to."

  attr :size, :string,
    default: "default",
    values: ~w(sm default lg full),
    doc:
      "How tall it may be from the top or the bottom, how wide from a side: `sm`, `default`, `lg` or `full`."

  attr :handle, :string,
    default: "bar",
    values: ~w(bar button none),
    doc:
      "`bar` only shows that it can be dragged. `button` also changes the resting height; use it with `snap_points`."

  attr :handle_label, :string,
    default: nil,
    doc: ~s|The handle button's name. Defaults to the translated "Change the height".|

  attr :show_close, :boolean,
    default: false,
    doc: "Shows a close button in the corner. shadcn's drawer has none; a `drawer_close` does it."

  attr :close_label, :string,
    default: nil,
    doc: ~s|The close button's name for assistive technology. Defaults to the translated "Close".|

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def drawer_content(assigns) do
    assigns =
      assign(assigns,
        overlay: @overlay,
        viewport: @viewport,
        content: [@content, @sizes[assigns.size], @dialog],
        handle_class: @handle,
        handle_button: @handle_button,
        close: @close
      )

    ~H"""
    <ui-drawer-backdrop
      hidden
      id={"#{@for}-backdrop"}
      class={@overlay}
      {MojaUI.SDK.part_attrs()}
    >
    </ui-drawer-backdrop>
    <ui-drawer-viewport id={"#{@for}-viewport"} class={@viewport} {MojaUI.SDK.part_attrs()}>
      <ui-drawer-content
        hidden
        id={"#{@for}-content"}
        class={cn([@content, @class])}
        {MojaUI.SDK.part_attrs()}
        {@rest}
      >
        <div
          :if={@handle == "bar"}
          id={"#{@for}-handle"}
          aria-hidden="true"
          class={@handle_class}
        >
        </div>
        <ui-drawer-handle
          :if={@handle == "button"}
          id={"#{@for}-handle"}
          {MojaUI.SDK.part_attrs()}
        >
          <button
            type="button"
            id={"#{@for}-handle-button"}
            class={@handle_button}
            aria-label={@handle_label || dgettext("moja_ui", "Change the height")}
            {MojaUI.SDK.part_attrs()}
          >
            <span class="h-2 w-full rounded-full bg-muted transition-colors group-hover/handle:bg-muted-foreground/40"></span>
          </button>
        </ui-drawer-handle>
        {render_slot(@inner_block)}
        <ui-drawer-close :if={@show_close} id={"#{@for}-close-x"} {MojaUI.SDK.part_attrs()}>
          <button
            type="button"
            id={"#{@for}-close-x-button"}
            class={@close}
            {MojaUI.SDK.part_attrs()}
          >
            <.icon name="x" />
            <span class="sr-only">{@close_label || dgettext("moja_ui", "Close")}</span>
          </button>
        </ui-drawer-close>
      </ui-drawer-content>
    </ui-drawer-viewport>
    """
  end

  ## Layout and text

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def drawer_header(assigns) do
    ~H"""
    <div
      class={cn(["flex flex-col gap-0.5 p-4 text-center md:gap-1.5 md:text-start", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def drawer_footer(assigns) do
    assigns = assign(assigns, :dialog_footer, @dialog_footer)

    ~H"""
    <div class={cn(["mt-auto flex flex-col gap-2 p-4", @dialog_footer, @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `drawer` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def drawer_title(assigns) do
    ~H"""
    <ui-drawer-title
      id={"#{@for}-title"}
      class={cn(["font-semibold text-foreground", @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-drawer-title>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `drawer` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def drawer_description(assigns) do
    ~H"""
    <ui-drawer-description
      id={"#{@for}-description"}
      class={cn(["text-sm text-muted-foreground", @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-drawer-description>
    """
  end

  # A close part binds the caller's button, its direct child, and UI SDK writes
  # ARIA and data attributes on that button too. The part's `phx-mounted`
  # protects both, since the caller's markup cannot carry it.
  defp wrapper_attrs do
    ignored = MojaUI.SDK.ignored_attributes()

    %{
      "phx-mounted" =>
        ignored
        |> JS.ignore_attributes()
        |> JS.ignore_attributes(ignored, to: {:inner, ":scope > button, :scope > a"})
    }
  end
end
