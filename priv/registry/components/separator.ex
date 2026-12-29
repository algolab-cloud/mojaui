defmodule MojaUI.Components.Separator do
  @moduledoc """
  A thin line that divides content, horizontal or vertical.

  Markup only, no JavaScript. A separator is decorative by default
  (`role="none"`): it is a visual rule, and a screen reader skips it. Set
  `decorative={false}` for a break that means something, such as the edge
  between two groups of a toolbar: it is then `role="separator"` with
  `aria-orientation`.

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

  `variant` changes the line: `dashed`, `dotted`, or `fade`, which is clear at both
  ends. With content it is a line with words in it, at the `align` you choose:

      <.separator>or</.separator>
      <.separator align="start" variant="dashed">Earlier</.separator>

  The words are ordinary text and are read out; only the lines beside them are
  decoration. A labelled separator is horizontal, and needs no `decorative`.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable.
  """
  use MojaUI.Component

  @moja_ui_name "separator"

  # The line of the other variants: a border or a gradient in place of the fill.
  @lines %{
    {"solid", "horizontal"} => nil,
    {"solid", "vertical"} => nil,
    {"dashed", "horizontal"} => "border-t border-dashed bg-transparent",
    {"dashed", "vertical"} => "border-s border-dashed bg-transparent",
    {"dotted", "horizontal"} => "border-t border-dotted bg-transparent",
    {"dotted", "vertical"} => "border-s border-dotted bg-transparent",
    {"fade", "horizontal"} => "bg-linear-to-r from-transparent via-border to-transparent",
    {"fade", "vertical"} => "bg-linear-to-b from-transparent via-border to-transparent"
  }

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

  attr :variant, :string,
    default: "solid",
    values: ~w(solid dashed dotted fade),
    doc: "The line. `fade` is clear at both ends."

  attr :align, :string,
    default: "center",
    values: ~w(start center end),
    doc: "Where the words of a labelled separator stand."

  attr :decorative, :boolean,
    default: true,
    doc:
      "Purely visual: `role=\"none\"`. With `false` it is `role=\"separator\"` " <>
        "and carries `aria-orientation`."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, doc: "Words in the line, such as \"or\". Horizontal only."

  def separator(%{inner_block: [_ | _]} = assigns) do
    if assigns.orientation != "horizontal" do
      raise ArgumentError, "<.separator> with words in it must be horizontal."
    end

    assigns =
      assigns
      |> assign(:line, cn(["h-px min-w-4 flex-1 bg-border", line(assigns.variant, "horizontal")]))
      # A line on one side only fades away from the words.
      |> assign(:lead, assigns.variant == "fade" && "from-transparent to-border rtl:-scale-x-100")
      |> assign(
        :trail,
        assigns.variant == "fade" && "from-border to-transparent rtl:-scale-x-100"
      )

    ~H"""
    <div
      data-slot="separator"
      data-orientation="horizontal"
      class={cn(["flex w-full items-center gap-3 text-xs text-muted-foreground", @class])}
      {@rest}
    >
      <span :if={@align != "start"} aria-hidden="true" class={cn([@line, @lead])}></span>
      <span data-slot="separator-label" class="min-w-0">{render_slot(@inner_block)}</span>
      <span :if={@align != "end"} aria-hidden="true" class={cn([@line, @trail])}></span>
    </div>
    """
  end

  def separator(assigns) do
    assigns =
      assign(
        assigns,
        :classes,
        cn([
          variants(@styles, assigns),
          line(assigns.variant, assigns.orientation),
          assigns.class
        ])
      )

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

  defp line(variant, orientation) do
    case @lines do
      %{{^variant, ^orientation} => class} ->
        class

      _ ->
        raise ArgumentError,
              "<.separator> has no variant #{inspect(variant)}; use solid, dashed, dotted or fade"
    end
  end
end
