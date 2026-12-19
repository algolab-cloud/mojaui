defmodule MojaUI.Components.Separator do
  @moduledoc """
  A thin line that divides content, horizontal or vertical.

  Class A: markup only, no JavaScript. A separator is decorative by default
  (`role="none"`): it is a visual rule, and a screen reader skips it. Set
  `decorative={false}` for a break that means something, such as the edge between
  two groups of a toolbar: it is then `role="separator"` with `aria-orientation`.

      <.separator />
      <.separator class="my-4" />
      <div class="flex h-5 items-center gap-4 text-sm">
        <div>Blog</div>
        <.separator orientation="vertical" />
        <div>Docs</div>
      </div>
      <.separator decorative={false} orientation="vertical" />

  A horizontal separator is `h-px w-full`; a vertical one is `w-px` and
  `h-full`, so it needs a parent with a height (a flex row with `h-5`, say).

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "separator"

  # The class strings of the shadcn/ui new-york v4 `separator` registry item. The
  # two `data-[orientation=…]` halves are split by orientation, so an unknown
  # orientation raises through `variants/2` instead of rendering nothing.
  @styles [
    base: "shrink-0 bg-border",
    variants: [
      orientation: %{
        "horizontal" => "data-[orientation=horizontal]:h-px data-[orientation=horizontal]:w-full",
        "vertical" => "data-[orientation=vertical]:h-full data-[orientation=vertical]:w-px"
      }
    ],
    defaults: [orientation: "horizontal"]
  ]

  attr :orientation, :string, default: "horizontal", values: ~w(horizontal vertical)

  attr :decorative, :boolean,
    default: true,
    doc:
      "Purely visual: `role=\"none\"`. With `false` it is `role=\"separator\"` " <>
        "and carries `aria-orientation`."

  attr :class, :any, default: nil
  attr :rest, :global

  def separator(assigns) do
    assigns = assign(assigns, :classes, cn([variants(@styles, assigns), assigns.class]))

    ~H"""
    <div
      data-slot="separator"
      data-orientation={@orientation}
      role={if @decorative, do: "none", else: "separator"}
      aria-orientation={if @decorative, do: nil, else: @orientation}
      class={@classes}
      {@rest}
    />
    """
  end
end
