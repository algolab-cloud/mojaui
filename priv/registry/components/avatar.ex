defmodule MojaUI.Components.Avatar do
  @moduledoc """
  A round picture of a person or a team, with initials when there is no picture.

  Class A: markup only, no JavaScript. Sizes and class strings are shadcn/ui
  new-york v4's (`size-8` by default, `sm` is `size-6`, `lg` is `size-10`).

      <.avatar>
        <.avatar_image src={@user.photo_url} alt={@user.name} />
        <.avatar_fallback>AJ</.avatar_fallback>
      </.avatar>

      <.avatar_group>
        <.avatar><.avatar_fallback>AJ</.avatar_fallback></.avatar>
        <.avatar><.avatar_fallback>BK</.avatar_fallback></.avatar>
        <.avatar_group_count>+3</.avatar_group_count>
      </.avatar_group>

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

  @moja_ui_name "avatar"
  @default_size MojaUI.default(:size, "default")

  @avatar_class "group/avatar relative flex size-8 shrink-0 overflow-hidden rounded-full select-none " <>
                  "data-[size=lg]:size-10 data-[size=sm]:size-6"

  # `size` is checked here and drawn by the `data-[size=…]` classes above, which
  # are the registry's.
  @styles [
    base: @avatar_class,
    variants: [size: %{"default" => "", "sm" => "", "lg" => ""}],
    defaults: [size: @default_size]
  ]

  # The image sits in the same box as the fallback and over it.
  @image_class "absolute inset-0 size-full bg-cover bg-center bg-no-repeat"

  # `text-foreground/60` is the registry's `text-muted-foreground` with a little
  # more contrast: on `bg-muted`, the light theme's muted text is 4.34:1, under
  # the 4.5:1 that axe asks of text this small. It reads as the same grey.
  @fallback_class "flex size-full items-center justify-center rounded-full bg-muted text-sm " <>
                    "text-foreground/60 group-data-[size=sm]/avatar:text-xs"

  @group_class "group/avatar-group flex -space-x-2 " <>
                 "*:data-[slot=avatar]:ring-2 *:data-[slot=avatar]:ring-background"

  @count_class "relative flex size-8 shrink-0 items-center justify-center rounded-full bg-muted " <>
                 "text-sm text-foreground/60 ring-2 ring-background " <>
                 "group-has-data-[size=lg]/avatar-group:size-10 " <>
                 "group-has-data-[size=sm]/avatar-group:size-6 [&>svg]:size-4 " <>
                 "group-has-data-[size=lg]/avatar-group:[&>svg]:size-5 " <>
                 "group-has-data-[size=sm]/avatar-group:[&>svg]:size-3"

  attr :size, :string,
    default: @default_size,
    values: ~w(default sm lg),
    doc: "`sm` is `size-6`, `default` is `size-8` and `lg` is `size-10`."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "An `avatar_image` and an `avatar_fallback`."

  def avatar(assigns) do
    assigns = assign(assigns, :classes, cn([variants(@styles, assigns), assigns.class]))

    ~H"""
    <span data-slot="avatar" data-size={@size} class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </span>
    """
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

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "Overlapping `avatar`s, then an optional count."

  def avatar_group(assigns) do
    assigns = assign(assigns, :classes, cn([@group_class, assigns.class]))

    ~H"""
    <div data-slot="avatar-group" class={@classes} {@rest}>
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
