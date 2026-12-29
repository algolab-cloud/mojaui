defmodule MojaUI.Components.Accordion do
  @moduledoc """
  A stack of headings that each open and close a section of content.

  Markup only, no JavaScript. Every item is a native `<details>`, so the browser
  opens, closes and (in `single` mode) keeps one item open at a time through the
  shared `name` attribute of the group.

      <.accordion :let={a} id="faq" value="shipping">
        <.accordion_item {a} value="shipping">
          <.accordion_trigger>Is shipping free?</.accordion_trigger>
          <.accordion_content>Orders over 50 USD ship free.</.accordion_content>
        </.accordion_item>
        <.accordion_item {a} value="returns">
          <.accordion_trigger>Can I return an item?</.accordion_trigger>
          <.accordion_content>Within 30 days.</.accordion_content>
        </.accordion_item>
      </.accordion>

  `type="multiple"` drops the shared `name`, so any number of items can be open.
  `value` is the item (a list of items for `multiple`) the server opens. Function
  components share no context, so `accordion/1` hands the group's name and the
  open values to its items through `:let`: spread them with `{a}` on each item.

  ## The open state survives a server patch

  The browser owns the open state of a `<details>`, and LiveView's DOM patch
  would close an item the server did not render as open. Every item therefore
  carries `phx-mounted={JS.ignore_attributes("open")}`, which makes LiveView skip
  the `open` attribute of that element in later patches. A counter that updates
  inside an open item (the `tick` example) leaves the item open.

  The server still sets the open items. The items' DOM ids and the group's
  `name` carry a short token made from `value` (`faq-shipping-1x2y`, name
  `faq-1x2y`), so when `value` changes, LiveView replaces the items and they
  mount open or closed as the server says. The new items have a new group name
  because the browser closes an open `<details>` that is inserted next to
  another open one of the same group. When `value` does not change, nothing is
  replaced and the items keep whatever the person did to them.

  A browser without `<details name>` (Firefox before 130) opens items
  independently in `single` mode.

  ## Keyboard

  Pattern: Accordion

  | Key | Action |
  |---|---|
  | `Tab`, `Shift+Tab` | Moves focus to the next or the previous heading |
  | `Enter`, `Space` | Opens or closes the focused item (in `single` mode, closes the open one) |
  """
  use MojaUI.Component
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "accordion"

  ## Root

  attr :id, :string,
    required: true,
    doc:
      "Prefixes the ids of the items and, with a token, names the group (the `name` of every `<details>`)."

  attr :type, :string,
    default: "single",
    values: ~w(single multiple),
    doc: "`single` keeps one item open at a time; `multiple` lets any number be open."

  attr :value, :any,
    default: nil,
    doc:
      "The item the server opens (a string or atom), or a list of them for `multiple`. " <>
        "A change replaces the items whose state changed."

  attr :variant, :string,
    default: "line",
    values: ~w(line separate),
    doc: "`line` puts a line between the items; `separate` makes each a box of its own."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc:
      "The items. `:let` gives `%{name:, group:, open_values:, variant:}`: spread it on each item."

  def accordion(assigns) do
    type = assigns.type

    unless type in ~w(single multiple) do
      raise ArgumentError,
            "invalid value #{inspect(type)} for attribute type. " <>
              "Allowed values: \"multiple\", \"single\""
    end

    open_values = open_values(assigns.value, type)

    token = open_values |> :erlang.phash2() |> Integer.to_string(36)

    assigns =
      assign(assigns, :group, %{
        name: if(type == "single", do: "#{assigns.id}-#{token}"),
        group: "#{assigns.id}-#{token}",
        open_values: open_values,
        variant: assigns.variant
      })

    ~H"""
    <div
      id={@id}
      data-slot="accordion"
      data-type={@type}
      class={cn(@class)}
      {@rest}
    >
      {render_slot(@inner_block, @group)}
    </div>
    """
  end

  defp open_values(nil, _type), do: []

  defp open_values(value, "single") do
    value |> List.wrap() |> Enum.take(1) |> Enum.map(&to_string/1)
  end

  defp open_values(value, "multiple"), do: value |> List.wrap() |> Enum.map(&to_string/1)

  ## Item

  attr :value, :string,
    required: true,
    doc: "The item's key, matched against the accordion's `value`."

  attr :open, :boolean,
    default: nil,
    doc: "Overrides the open state taken from `open_values`. Leave `nil` inside an accordion."

  attr :name, :string,
    default: nil,
    doc: "The `<details name>` group, from the accordion's `:let`."

  attr :group, :string,
    default: nil,
    doc: "The accordion's id and token, from the accordion's `:let`."

  attr :open_values, :list,
    default: [],
    doc: "The values the server opens, from the accordion's `:let`."

  attr :variant, :string,
    default: "line",
    values: ~w(line separate),
    doc: "From the accordion's `:let`."

  attr :id, :string,
    default: nil,
    doc:
      "Defaults to the accordion's id, the token and the `value`. Give one only outside an accordion."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "An `accordion_trigger` and an `accordion_content`."

  def accordion_item(assigns) do
    value = to_string(assigns.value)

    open? =
      case assigns.open do
        nil -> value in assigns.open_values
        open -> open
      end

    assigns =
      assigns
      |> assign(:value, value)
      |> assign(:open?, open?)
      |> assign(:dom_id, assigns.id || derived_id(assigns.group, value))

    ~H"""
    <details
      id={@dom_id}
      name={@name}
      open={@open?}
      phx-mounted={JS.ignore_attributes("open")}
      data-slot="accordion-item"
      data-value={@value}
      class={
        cn([
          "border-b last:border-b-0 [&[open]>summary>svg[data-mark=chevron]]:rotate-180 [&[open]>summary>svg[data-mark=plus]]:rotate-45",
          @variant == "separate" &&
            "mb-2 rounded-lg border bg-card px-4 text-card-foreground shadow-xs last:mb-0 last:border-b",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </details>
    """
  end

  defp derived_id(nil, _value), do: nil

  defp derived_id(group, value) do
    slug = String.replace(value, ~r/[^\w-]+/u, "_")
    "#{group}-#{slug}"
  end

  ## Trigger

  attr :class, :any, default: nil
  attr :rest, :global

  attr :icon, :string,
    default: "chevron",
    values: ~w(chevron plus none),
    doc:
      "The mark at the end: a `chevron` that turns over, a `plus` that turns to a cross, or none."

  slot :inner_block, required: true, doc: "The heading text. The mark follows it."

  def accordion_trigger(assigns) do
    ~H"""
    <summary
      data-slot="accordion-trigger"
      class={
        cn([
          "flex flex-1 cursor-pointer list-none items-start justify-between gap-4 rounded-md py-4 " <>
            "text-start text-sm font-medium transition-colors hover:underline " <>
            "[&::-webkit-details-marker]:hidden",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
      <.icon
        :if={@icon != "none"}
        name={if @icon == "plus", do: "plus", else: "chevron-down"}
        data-mark={@icon}
        class="pointer-events-none size-4 shrink-0 translate-y-0.5 text-muted-foreground transition-transform duration-(--motion-base) ease-enter"
      />
    </summary>
    """
  end

  ## Content

  attr :class, :any, default: nil, doc: "Merged onto the padded inner element."
  attr :rest, :global
  slot :inner_block, required: true

  def accordion_content(assigns) do
    ~H"""
    <div data-slot="accordion-content" class="overflow-hidden text-sm" {@rest}>
      <div class={cn(["pt-0 pb-4", @class])}>{render_slot(@inner_block)}</div>
    </div>
    """
  end
end
