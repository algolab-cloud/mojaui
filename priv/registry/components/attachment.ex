defmodule MojaUI.Components.Attachment do
  @moduledoc """
  A file, image or link attached to a message or a form, with its state.

  Class A: markup only, no JavaScript. The look is shadcn/ui new-york v4's
  `attachment` and its parts:

      <.attachment state="uploading" id="a1">
        <.attachment_media><.spinner /></.attachment_media>
        <.attachment_content>
          <.attachment_title>report.pdf</.attachment_title>
          <.attachment_description>42%</.attachment_description>
        </.attachment_content>
        <.attachment_actions>
          <.attachment_action label="Remove" phx-click="remove"><.icon name="x" /></.attachment_action>
        </.attachment_actions>
      </.attachment>

  `state` is `idle` (a dashed drop target), `uploading`, `processing`, `error`
  or `done`. The media pulses while a file is `uploading` or `processing`, and
  those two states set `aria-busy="true"`. An `error` state reddens the border,
  the media and the description. `size` is `default`, `sm` or `xs`;
  `orientation` is `horizontal` or `vertical` (a small tile, for images).

  `attachment_media` holds an icon, a spinner or an `<img>` (`variant="image"`,
  dimmed until the file is done). `attachment_trigger` makes the whole
  attachment one button or link, laid over the content; its `label` is required
  because the trigger has no text of its own. `attachment_actions` and
  `attachment_action` (a ghost `icon-xs` `button`) sit above the trigger, so
  they stay clickable. `attachment_group` is a row that scrolls sideways; it is a
  tab stop, so a keyboard can scroll it. Name it with `aria-label`.

  In place of shadcn's `shimmer` on the title, the media has `animate-pulse`, which
  stops under `prefers-reduced-motion`: a pulsing title fades below 4.5:1 contrast. It also uses `scroll-fade-x`, which is not a
  Tailwind utility; the group scrolls without a fade.

  ## Keyboard

  Pattern: none

  No keys of its own. The trigger and the actions are ordinary buttons or
  links: `Tab` reaches them, `Enter` or `Space` activates them.
  `Tab` also reaches an `attachment_group`, which scrolls with the arrow keys.
  """
  use MojaUI.Component
  import MojaUI.Components.Button, only: [button: 1]

  @moja_ui_name "attachment"

  @states ~w(idle uploading processing error done)

  # The class strings of the shadcn/ui new-york v4 `attachment` registry item
  # (MIT; THIRD_PARTY_NOTICES.md), in order. Changed on purpose:
  # `focus-within:ring-1 focus-within:ring-ring/50` on the root and
  # `outline-none` on the trigger are removed (CONVENTIONS.md, "Focus"):
  # `moja_ui.css` outlines the trigger, which covers the attachment.
  # The description is `text-destructive`, not shadcn's `/80`, which fails 4.5:1 contrast.
  # `shimmer` is not a Tailwind utility: `animate-pulse motion-reduce:animate-none`
  # on the media in its place (on the title it would fade the text below 4.5:1). The actions' `right-3` is `end-3` (logical direction).
  @styles [
    base:
      "group/attachment relative flex w-fit max-w-full min-w-0 shrink-0 flex-wrap rounded-xl border " <>
        "bg-card text-card-foreground transition-colors has-[>a,>button]:hover:bg-muted/50 " <>
        "data-[state=error]:border-destructive/30 data-[state=idle]:border-dashed",
    variants: [
      size: %{
        "default" =>
          "gap-2 text-sm has-data-[slot=attachment-content]:px-2.5 has-data-[slot=attachment-content]:py-2 " <>
            "has-data-[slot=attachment-media]:p-2",
        "sm" =>
          "gap-2.5 text-xs has-data-[slot=attachment-content]:px-2 has-data-[slot=attachment-content]:py-1.5 " <>
            "has-data-[slot=attachment-media]:p-1.5",
        "xs" =>
          "gap-1.5 rounded-lg text-xs has-data-[slot=attachment-content]:px-1.5 " <>
            "has-data-[slot=attachment-content]:py-1 has-data-[slot=attachment-media]:p-1"
      },
      orientation: %{
        "horizontal" => "min-w-40 items-center",
        "vertical" => "w-24 flex-col has-data-[slot=attachment-content]:w-30"
      }
    ],
    defaults: [size: "default", orientation: "horizontal"]
  ]

  @media_styles [
    base:
      "relative flex aspect-square w-10 shrink-0 items-center justify-center overflow-hidden rounded-lg " <>
        "bg-muted text-foreground group-data-[orientation=vertical]/attachment:w-full " <>
        "group-data-[size=sm]/attachment:w-8 group-data-[size=xs]/attachment:w-7 " <>
        "group-data-[size=xs]/attachment:rounded-md group-data-[state=error]/attachment:bg-destructive/10 " <>
        "group-data-[state=error]/attachment:text-destructive " <>
        "group-data-[state=processing]/attachment:animate-pulse " <>
        "group-data-[state=uploading]/attachment:animate-pulse motion-reduce:animate-none " <>
        "[&_svg]:pointer-events-none [&_svg:not([class*='size-'])]:size-4 " <>
        "group-data-[orientation=vertical]/attachment:[&_svg:not([class*='size-'])]:size-6 " <>
        "group-data-[size=xs]/attachment:[&_svg:not([class*='size-'])]:size-3.5",
    variants: [
      variant: %{
        "icon" => "",
        "image" =>
          "opacity-60 group-data-[state=done]/attachment:opacity-100 " <>
            "group-data-[state=idle]/attachment:opacity-100 *:[img]:aspect-square " <>
            "*:[img]:w-full *:[img]:object-cover"
      }
    ],
    defaults: [variant: "icon"]
  ]

  attr :id, :string, default: nil

  attr :state, :string,
    default: "done",
    values: @states,
    doc: "`idle` (a dashed drop target), `uploading`, `processing`, `error` or `done`."

  attr :size, :string, default: "default", values: ~w(default sm xs)
  attr :orientation, :string, default: "horizontal", values: ~w(horizontal vertical)
  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "`attachment_media`, `attachment_content`, `attachment_actions`, `attachment_trigger`."

  @doc "The attachment's frame. It carries the state, size and orientation its parts style from."
  def attachment(assigns) do
    unless assigns.state in @states do
      raise ArgumentError,
            "<.attachment state=#{inspect(assigns.state)}> is not one of #{Enum.join(@states, ", ")}"
    end

    assigns = assign(assigns, :classes, cn([variants(@styles, assigns), assigns.class]))

    ~H"""
    <div
      id={@id}
      data-slot="attachment"
      data-state={@state}
      data-size={@size}
      data-orientation={@orientation}
      aria-busy={@state in ~w(uploading processing) && "true"}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :variant, :string, default: "icon", values: ~w(icon image)
  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "An icon, a `spinner`, or an `<img>` with `variant=\"image\"`."

  @doc "The square that holds the file's icon, spinner or thumbnail."
  def attachment_media(assigns) do
    assigns = assign(assigns, :classes, cn([variants(@media_styles, assigns), assigns.class]))

    ~H"""
    <div data-slot="attachment-media" data-variant={@variant} class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "`attachment_title` and `attachment_description`."

  @doc "The text column."
  def attachment_content(assigns) do
    ~H"""
    <div
      data-slot="attachment-content"
      class={
        cn([
          "max-w-full min-w-0 flex-1 leading-tight group-data-[orientation=vertical]/attachment:px-1",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "The file name, cut short when it does not fit."
  def attachment_title(assigns) do
    ~H"""
    <span
      data-slot="attachment-title"
      class={
        cn([
          "block max-w-full min-w-0 truncate font-medium",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </span>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "The line under the name: a size, a percentage or an error. Red in the `error` state."
  def attachment_description(assigns) do
    ~H"""
    <span
      data-slot="attachment-description"
      class={
        cn([
          "mt-0.5 block min-w-0 max-w-full truncate text-xs text-muted-foreground " <>
            "group-data-[state=error]/attachment:text-destructive",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </span>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "`attachment_action`s."

  @doc "The row of actions. It sits above the trigger, so its buttons stay clickable."
  def attachment_actions(assigns) do
    ~H"""
    <div
      data-slot="attachment-actions"
      class={
        cn([
          "relative z-20 flex shrink-0 items-center " <>
            "group-data-[orientation=vertical]/attachment:absolute " <>
            "group-data-[orientation=vertical]/attachment:top-3 " <>
            "group-data-[orientation=vertical]/attachment:end-3 " <>
            "group-data-[orientation=vertical]/attachment:gap-1",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :variant, :string,
    default: "ghost",
    values: ~w(default secondary outline ghost link destructive)

  attr :size, :string,
    default: "icon-xs",
    values: ~w(default xs sm lg icon icon-xs icon-sm icon-lg)

  attr :label, :string,
    default: nil,
    doc: "The accessible name. Required for the icon sizes, which show no text."

  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(navigate patch href disabled download target rel),
    doc: "Spread on the `button`."

  slot :inner_block, required: true

  @doc "A small ghost `button` for the attachment: remove, retry, download."
  def attachment_action(assigns) do
    ~H"""
    <.button
      variant={@variant}
      size={@size}
      label={@label}
      class={@class}
      {@rest}
    >
      {render_slot(@inner_block)}
    </.button>
    """
  end

  attr :label, :string,
    required: true,
    doc: "The accessible name. The trigger has no text of its own, so it is required."

  attr :navigate, :string, default: nil
  attr :patch, :string, default: nil
  attr :href, :string, default: nil
  attr :type, :string, default: "button", values: ~w(button submit reset)
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(disabled download target rel)

  @doc """
  A button or a link laid over the whole attachment (preview, download, open).
  A `navigate`, `patch` or `href` makes it a link.
  """
  def attachment_trigger(assigns) do
    if assigns.label in [nil, ""] do
      raise ArgumentError,
            "<.attachment_trigger> has no text, so it needs a `label` (its accessible name). " <>
              "Add label={dgettext(\"moja_ui\", \"…\")}."
    end

    assigns =
      assigns
      |> assign(
        :classes,
        cn([
          # The radius is the attachment's, so the focus outline follows its corners.
          "absolute inset-0 z-10 rounded-xl group-data-[size=xs]/attachment:rounded-lg",
          assigns.class
        ])
      )
      |> assign(
        :link_attrs,
        for(
          {k, v} <- [navigate: assigns.navigate, patch: assigns.patch, href: assigns.href],
          v != nil,
          do: {k, v}
        )
      )

    trigger_markup(assigns)
  end

  defp trigger_markup(%{link_attrs: [_ | _]} = assigns) do
    ~H"""
    <.link {@link_attrs} data-slot="attachment-trigger" aria-label={@label} class={@classes} {@rest}></.link>
    """
  end

  defp trigger_markup(assigns) do
    ~H"""
    <button
      type={@type}
      data-slot="attachment-trigger"
      aria-label={@label}
      class={@classes}
      {@rest}
    ></button>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "`attachment`s."

  @doc "A row of attachments that scrolls sideways and snaps."
  def attachment_group(assigns) do
    ~H"""
    <div
      data-slot="attachment-group"
      role="group"
      tabindex="0"
      class={
        cn([
          "flex min-w-0 snap-x snap-mandatory scroll-px-1 gap-3 overflow-x-auto overscroll-x-contain " <>
            "py-1 [scrollbar-width:none] *:data-[slot=attachment]:flex-none " <>
            "*:data-[slot=attachment]:snap-start",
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
