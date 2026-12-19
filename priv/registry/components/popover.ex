defmodule MojaUI.Components.Popover do
  @moduledoc """
  Rich content in a box beside its trigger, opened with a press: a short form,
  a set of options, details about the thing it belongs to.

  Class C: UI SDK's popover (`import "moja_ui/popover"`). Strategy: attrs. The
  content stays live, so forms and server updates inside it work while it is
  open (`docs/decisions/M0-01-container-strategy.md`).

      <.popover id="dimensions" open={@editing} on_open_change="editing">
        <.popover_trigger for="dimensions" variant="outline">Open popover</.popover_trigger>
        <.popover_content for="dimensions">
          <.popover_header>
            <.popover_title for="dimensions">Dimensions</.popover_title>
            <.popover_description for="dimensions">Set the dimensions for the layer.</.popover_description>
          </.popover_header>
          …
        </.popover_content>
      </.popover>

  Every part takes `for`, the `id` of its `popover`. Function components share
  no context, and UI SDK needs a stable server-rendered `id` on every part, so
  each part derives its own from it: `dimensions-trigger`,
  `dimensions-content`, `dimensions-title` and so on.

  `popover_trigger` renders its own button, styled with the button's `variant`
  and `size` (`button_variants/1`), so that the button has a server-rendered
  `id` (`dimensions-trigger-button`). UI SDK gives a trigger button without an
  `id` one of its own; the next patch then replaces that button, and focus can
  no longer return to it when the popover closes. `popover_close` wraps the
  caller's button, which needs no `id`.

  The content opens under the trigger (`side="bottom"`), its start edge lined
  up with the trigger's (`align="start"`), 4 px away (`side_offset`). It flips
  to the other side when there is no room. `popover_anchor` marks another
  element to place it against: give the content `anchor`.

  `popover_title` is optional. When it is there, UI SDK points the content's
  `aria-labelledby` at it, which gives the popover its name;
  `popover_description` becomes `aria-describedby`.

  ## Opening and closing

  - The person opens it with the trigger, and closes it with the trigger,
    Escape, a press outside, moving focus out of it, or a `popover_close`.
  - The server owns `open`. Changing it opens or closes the popover without an
    event coming back.
  - `MojaUI.JS.open("#dimensions")` and `MojaUI.JS.close("#dimensions")` open
    and close it from any `phx-click`, in the browser only: like a server
    change, they send no `on_open_change`.
  - When the person opens or closes it, `on_open_change` receives
    `%{"id" => "dimensions", "open" => false}`, so the server's state can
    follow. Without `on_open_change` the server is not told.

  ## Keyboard

  Pattern: Dialog (non-modal)

  | Key | Action |
  |---|---|
  | `Enter` | On the trigger: opens or closes the popover. Focus moves to the first focusable element inside |
  | `Space` | On the trigger: opens or closes the popover |
  | `Tab` | Moves through the popover in order; from the last element, to the element after the trigger, which closes it |
  | `Shift + Tab` | From the first element, back to the trigger |
  | `Escape` | Closes the popover and returns focus to the trigger |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.SDK, only: [sdk_root: 1]

  @moja_ui_name "popover"
  @default_size MojaUI.default(:size, "default")

  # Class strings of the shadcn/ui new-york v4 `popover` registry item, in order.
  # Changed on purpose:
  # - The focus ring follows D7 (CONVENTIONS.md, "Focus"): `outline-hidden` on
  #   the content is gone.
  # - `origin-(--radix-popover-content-transform-origin)` is UI SDK's
  #   `origin-(--transform-origin)`.
  # - Radix's `data-[state=…]:animate-*` and `slide-in-from-*` classes need
  #   tw-animate-css, which MojaUI does not ship. UI SDK marks the first and
  #   last frame with `data-starting-style` and `data-ending-style`, so the same
  #   fade and zoom are plain transitions on those attributes, off under
  #   reduced motion.
  # - `m-0`: UI SDK shows the content in the top layer (the `popover`
  #   attribute), whose browser style centres it with `margin: auto`.
  @content "z-50 m-0 w-72 origin-(--transform-origin) rounded-md border bg-popover p-4 " <>
             "text-popover-foreground shadow-md transition-[opacity,scale] duration-150 ease-out " <>
             "data-starting-style:scale-95 data-starting-style:opacity-0 " <>
             "data-ending-style:scale-95 data-ending-style:opacity-0 " <>
             "motion-reduce:transition-none"

  ## Root

  attr :id, :string,
    required: true,
    doc: "The popover's id. Every part takes it as `for` and derives its own id from it."

  attr :open, :boolean,
    default: false,
    doc: "Whether the popover is open. The server owns it; changing it sends no event back."

  attr :on_open_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person opens or closes it: `%{"id" => id, "open" => boolean}`.|

  attr :target, :any, default: nil, doc: "`phx-target` for `on_open_change`."
  attr :class, :any, default: nil, doc: "Merged onto the wrapper, which is `display: contents`."
  attr :rest, :global
  slot :inner_block, required: true

  def popover(assigns) do
    ~H"""
    <.sdk_root
      id={@id}
      strategy="attrs"
      open={@open}
      on_open_change={@on_open_change}
      target={@target}
      class={cn(["contents", @class])}
      {@rest}
    >
      <ui-popover data-moja-el id={"#{@id}-popover"} {MojaUI.SDK.part_attrs()}>
        {render_slot(@inner_block)}
      </ui-popover>
    </.sdk_root>
    """
  end

  ## Trigger, anchor and close

  attr :for, :string, required: true, doc: "The `id` of the `popover` this part belongs to."

  attr :variant, :string,
    default: "outline",
    doc: "The button's variant, as on `button`: `default`, `outline`, `secondary`, `ghost`…"

  attr :size, :string, default: @default_size, doc: "The button's size, as on `button`."

  attr :label, :string,
    default: nil,
    doc: "The button's name for assistive technology. Required when it shows only an icon."

  attr :class, :any, default: nil, doc: "Merged onto the button."
  attr :rest, :global, doc: "Spread on the button."
  slot :inner_block, required: true, doc: "The button's content."

  def popover_trigger(assigns) do
    if String.starts_with?(assigns.size, "icon") and is_nil(assigns.label) do
      raise ArgumentError,
            "popover_trigger with size #{inspect(assigns.size)} shows only an icon, " <>
              "so it needs a `label` (its accessible name)"
    end

    assigns =
      assign(
        assigns,
        :classes,
        button_variants(variant: assigns.variant, size: assigns.size)
      )

    ~H"""
    <ui-popover-trigger id={"#{@for}-trigger"} {MojaUI.SDK.part_attrs()}>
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
    </ui-popover-trigger>
    """
  end

  @doc """
  An element to place the content against instead of the trigger, as shadcn's
  `PopoverAnchor`. Give `popover_content` the `anchor` attribute to use it.
  """
  attr :for, :string, required: true, doc: "The `id` of the `popover` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def popover_anchor(assigns) do
    ~H"""
    <div id={"#{@for}-anchor"} data-slot="popover-anchor" class={@class} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `popover` this part belongs to."

  attr :id, :string,
    default: nil,
    doc:
      ~s|Defaults to `"<for>-close"`. Give each further `popover_close` in one popover its own.|

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "One button (`<.button>` or `<button>`), which closes the popover."

  def popover_close(assigns) do
    ~H"""
    <ui-popover-close id={@id || "#{@for}-close"} class={@class} {wrapper_attrs()} {@rest}>
      {render_slot(@inner_block)}
    </ui-popover-close>
    """
  end

  ## Content

  attr :for, :string, required: true, doc: "The `id` of the `popover` this part belongs to."

  attr :side, :string,
    default: "bottom",
    values: ~w(top right bottom left),
    doc: "The trigger's edge it opens on. It flips to the other side when there is no room."

  attr :align, :string,
    default: "start",
    values: ~w(start center end),
    doc: "How it lines up with the trigger along that edge. `start` and `end` follow `dir`."

  attr :side_offset, :integer, default: 4, doc: "Pixels between the trigger and the content."
  attr :align_offset, :integer, default: 0, doc: "Pixels it shifts along the trigger's edge."

  attr :anchor, :boolean,
    default: false,
    doc: "Places it against the `popover_anchor` of the same popover instead of the trigger."

  attr :class, :any, default: nil, doc: "Merged with the content's classes; yours win (`w-80`)."
  attr :rest, :global
  slot :inner_block, required: true

  def popover_content(assigns) do
    assigns =
      assign(assigns,
        content: @content,
        anchor_selector: if(assigns.anchor, do: "##{assigns.for}-anchor")
      )

    ~H"""
    <ui-popover-content
      hidden
      id={"#{@for}-content"}
      side={@side}
      align={@align}
      side-offset={@side_offset}
      align-offset={@align_offset}
      anchor={@anchor_selector}
      class={cn([@content, @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-popover-content>
    """
  end

  ## Layout and text

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def popover_header(assigns) do
    ~H"""
    <div data-slot="popover-header" class={cn(["flex flex-col gap-1 text-sm", @class])} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `popover` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def popover_title(assigns) do
    ~H"""
    <ui-popover-title
      id={"#{@for}-title"}
      class={cn(["block font-medium", @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-popover-title>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `popover` this part belongs to."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def popover_description(assigns) do
    ~H"""
    <ui-popover-description
      id={"#{@for}-description"}
      class={cn(["block text-muted-foreground", @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-popover-description>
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
