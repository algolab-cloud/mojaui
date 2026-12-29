defmodule MojaUI.Components.Avatar do
  @moduledoc """
  A round picture of a person or a team, with initials when there is no picture.

  Markup only, no JavaScript. Sizes and class strings are shadcn/ui new-york
  v4's (`size-8` by default, `sm` is `size-6`, `lg` is `size-10`).

      <.avatar>
        <.avatar_image src={@user.photo_url} alt={@user.name} />
        <.avatar_fallback>AJ</.avatar_fallback>
      </.avatar>

      <.avatar_group>
        <.avatar><.avatar_fallback>AJ</.avatar_fallback></.avatar>
        <.avatar><.avatar_fallback>BK</.avatar_fallback></.avatar>
        <.avatar_group_count>+3</.avatar_group_count>
      </.avatar_group>

  ## Shape, ring and status

  `shape="square"` has the corners of a control, for a team or an organisation.
  `ring` draws a coloured ring with a gap around it, for the person whose turn it
  is. `status` puts a dot on the corner, with its word for a screen reader ("Online",
  or your own `status_label`), and `pulse` lets a light leave the dot, for
  something live:

      <.avatar status="online" pulse ring="primary">…</.avatar>

  A colour alone says little: where the status matters, write the word beside the
  avatar too. The ring reaches 4 px outside the avatar: leave it that room in a parent
  that clips. In a group, `spacing` sets how far the avatars overlap. `tight` is for
  pictures: it covers part of the initials, which read best with `loose` or `none`.

  ## Movement under the pointer

  `hover="grow"` lets an avatar grow a little. `<.avatar_group hover="spread">` moves the
  avatars apart, so each is seen whole. An avatar or a group inside a link or a button
  follows that one, also with the keyboard. Nothing around it moves, so a group that spreads
  goes over what stands after it: leave it that room, for example with `class="me-8"`.

      <.avatar_group hover="spread">…</.avatar_group>

  ## The fallback

  The fallback sits under the image, and the image is drawn over it. With no
  `src` (the part is left out, or `src` is `nil`) only the fallback shows, with
  no JavaScript at all. When a `src` fails to load (a broken link, an offline
  device, a 404), the image paints nothing and the fallback stays visible.

  Radix, and shadcn after it, track the load state in JavaScript. This component
  has no script: `avatar_image` draws the picture as a CSS `background-image` on
  a `role="img"` element named by `alt`, because a failed `<img>` paints a broken
  image icon and its alt text over the fallback in every browser, and no
  attribute or selector hides that in all of them. A picture with transparent
  pixels lets the fallback show through. The trade-off of a background is that
  the picture is not selectable, has no `loading="lazy"` and is not printed by
  default; use a plain `<img>` where you need those.

  `alt` is required on `avatar_image`: it is the avatar's accessible name. The
  fallback's initials are read after it, so keep the initials short.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "avatar"
  @default_size MojaUI.default(:size, "default")

  @avatar_class "group/avatar relative flex size-8 shrink-0 overflow-hidden rounded-full select-none " <>
                  "data-[size=lg]:size-10 data-[size=sm]:size-6"

  # `size` is checked here and drawn by the `data-[size=…]` classes above, which
  # are the registry's.
  @styles [
    base: @avatar_class,
    variants: [
      size: %{"default" => "", "sm" => "", "lg" => ""},
      # The movement itself is `data-hover` in `moja_ui.css`.
      hover: %{"none" => "", "grow" => "transition-[scale] duration-(--motion-base) ease-enter"}
    ],
    defaults: [size: @default_size, hover: "none"]
  ]

  # The image sits in the same box as the fallback and over it.
  @image_class "absolute inset-0 size-full bg-cover bg-center bg-no-repeat"

  @fallback_class "flex size-full items-center justify-center rounded-full bg-muted text-sm " <>
                    "text-muted-foreground group-data-[size=sm]/avatar:text-xs"

  @group_class "group/avatar-group flex -space-x-2 " <>
                 "*:data-[slot=avatar]:ring-2 *:data-[slot=avatar]:ring-background"

  @spacings %{
    "tight" => "-space-x-3",
    "default" => nil,
    "loose" => "-space-x-1",
    "none" => "gap-1.5 space-x-0"
  }

  # How far each step of `hover="spread"` goes: as far as they overlap.
  @spreads %{
    "tight" => "[--spread:0.75rem]",
    "default" => "[--spread:0.5rem]",
    "loose" => "[--spread:0.25rem]",
    "none" => "[--spread:0.125rem]"
  }

  @rings %{
    "none" => nil,
    "neutral" => "ring-2 ring-muted-foreground ring-offset-2 ring-offset-background",
    "primary" => "ring-2 ring-primary ring-offset-2 ring-offset-background",
    "success" => "ring-2 ring-success ring-offset-2 ring-offset-background",
    "destructive" => "ring-2 ring-destructive ring-offset-2 ring-offset-background"
  }

  # The picture and the initials are clipped by the avatar, except when a dot has
  # to stand on its edge: then they take the shape themselves.
  @shapes %{
    "circle" => nil,
    "square" => "rounded-md *:data-[slot=avatar-fallback]:rounded-md"
  }

  @dots %{
    "online" => "bg-success",
    "away" => "bg-warning",
    "busy" => "bg-destructive",
    "offline" => "bg-muted-foreground"
  }

  @count_class "relative flex size-8 shrink-0 items-center justify-center rounded-full bg-muted " <>
                 "text-sm text-muted-foreground ring-2 ring-background " <>
                 "group-has-data-[size=lg]/avatar-group:size-10 " <>
                 "group-has-data-[size=sm]/avatar-group:size-6 [&>svg]:size-4 " <>
                 "group-has-data-[size=lg]/avatar-group:[&>svg]:size-5 " <>
                 "group-has-data-[size=sm]/avatar-group:[&>svg]:size-3"

  attr :size, :string,
    default: @default_size,
    values: ~w(default sm lg),
    doc: "`sm` is `size-6`, `default` is `size-8` and `lg` is `size-10`."

  attr :shape, :string,
    default: "circle",
    values: ~w(circle square),
    doc: "`square` has the corners of a control, for a team or an organisation."

  attr :ring, :string,
    default: "none",
    values: ~w(none neutral primary success destructive),
    doc: "A coloured ring around the avatar, with a gap."

  attr :status, :string,
    default: nil,
    values: [nil | ~w(online away busy offline)],
    doc: "A dot on the corner, with its word for a screen reader."

  attr :status_label, :string,
    default: nil,
    doc: "The hidden word of `status`. Defaults to the translated \"Online\", \"Away\" and so on."

  attr :pulse, :boolean,
    default: false,
    doc: "The dot of `status` sends out a light, for something live."

  attr :hover, :string,
    default: "none",
    values: ~w(none grow),
    doc: "`grow`: the avatar grows a little under the pointer."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "An `avatar_image` and an `avatar_fallback`."

  def avatar(assigns) do
    assigns =
      assigns
      |> assign(
        :classes,
        cn([
          variants(@styles, assigns),
          fetch!(@shapes, :shape, assigns.shape),
          fetch!(@rings, :ring, assigns.ring),
          assigns.status &&
            ["overflow-visible *:data-[slot=avatar-image]:rounded-full"] ++
              [assigns.shape == "square" && "*:data-[slot=avatar-image]:rounded-md"],
          assigns.class
        ])
      )
      |> assign(:dot, assigns.status && fetch!(@dots, :status, assigns.status))

    ~H"""
    <span
      data-slot="avatar"
      data-size={@size}
      data-hover={@hover != "none" && @hover}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}<span
        :if={@status}
        data-slot="avatar-status"
        data-status={@status}
        class={[
          "absolute end-0 bottom-0 size-2.5 rounded-full ring-2 ring-background",
          "group-data-[size=lg]/avatar:size-3 group-data-[size=sm]/avatar:size-2",
          @shape == "square" && "translate-1/4 rtl:-translate-x-1/4",
          @dot
        ]}
      ><span
        :if={@pulse}
        aria-hidden="true"
        class={["absolute inset-0 animate-ping rounded-full motion-reduce:hidden", @dot]}
      ></span><span class="sr-only">{@status_label || status_word(@status)}</span></span>
    </span>
    """
  end

  defp status_word("online"), do: dgettext("moja_ui", "Online")
  defp status_word("away"), do: dgettext("moja_ui", "Away")
  defp status_word("busy"), do: dgettext("moja_ui", "Busy")
  defp status_word("offline"), do: dgettext("moja_ui", "Offline")

  defp fetch!(map, name, value) do
    case map do
      %{^value => class} ->
        class

      _ ->
        raise ArgumentError,
              "<.avatar> has no #{name} #{inspect(value)}; use one of #{inspect(Map.keys(map))}"
    end
  end

  attr :src, :string,
    required: true,
    doc:
      "The picture's URL. `nil` or `\"\"` renders nothing, so the fallback shows " <>
        "(a missing photo in your data is `nil`)."

  attr :alt, :string,
    required: true,
    doc: "The accessible name of the picture: usually the person's name."

  attr :class, :any, default: nil
  attr :rest, :global

  def avatar_image(%{src: src} = assigns) when src in [nil, ""], do: ~H""

  def avatar_image(assigns) do
    alt = Map.get(assigns, :alt)

    if not is_binary(alt) do
      raise ArgumentError,
            "<.avatar_image> needs an `alt`, the picture's accessible name. " <>
              "Pass alt=\"\" only when a name sits next to the avatar."
    end

    assigns =
      assigns
      |> assign(
        :alt_attrs,
        if(alt == "", do: %{"aria-hidden": "true"}, else: %{role: "img", "aria-label": alt})
      )
      |> assign(:style, "background-image: url(\"#{css_url(assigns.src)}\")")
      |> assign(:classes, cn([@image_class, assigns.class]))

    ~H"""
    <span {@alt_attrs} data-slot="avatar-image" style={@style} class={@classes} {@rest} />
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The initials, or an icon."

  def avatar_fallback(assigns) do
    assigns = assign(assigns, :classes, cn([@fallback_class, assigns.class]))

    ~H"""
    <span data-slot="avatar-fallback" class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </span>
    """
  end

  attr :spacing, :string,
    default: "default",
    values: ~w(tight default loose none),
    doc:
      "How far the avatars overlap. `tight` is for pictures, and `none` sets them side by side."

  attr :hover, :string,
    default: "none",
    values: ~w(none spread),
    doc: "`spread`: the avatars move apart under the pointer. Leave room after the group."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "Overlapping `avatar`s, then an optional count."

  def avatar_group(assigns) do
    spacing = fetch!(@spacings, :spacing, assigns.spacing)
    hover = fetch!(%{"none" => nil, "spread" => @spreads[assigns.spacing]}, :hover, assigns.hover)
    assigns = assign(assigns, :classes, cn([@group_class, spacing, hover, assigns.class]))

    ~H"""
    <div
      data-slot="avatar-group"
      data-hover={@hover != "none" && @hover}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The count, such as `+3`."

  def avatar_group_count(assigns) do
    assigns = assign(assigns, :classes, cn([@count_class, assigns.class]))

    ~H"""
    <div data-slot="avatar-group-count" class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end

  # A URL inside a quoted CSS `url("…")`. Quotes, backslashes, brackets and
  # control characters are percent-encoded, so a URL cannot close the string or
  # add a declaration. The browser decodes them again when it fetches.
  defp css_url(src) do
    for <<byte <- src>>, into: "" do
      if byte in ~c|"'\\()<>| or byte < 32 or byte == 127 do
        "%" <> Base.encode16(<<byte>>)
      else
        <<byte>>
      end
    end
  end
end
