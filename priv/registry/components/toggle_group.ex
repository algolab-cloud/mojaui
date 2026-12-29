defmodule MojaUI.Components.ToggleGroup do
  @moduledoc """
  A row of toggle buttons that share one value, such as text formatting or a view switch.

  Built on UI SDK's toggle group (`import "moja_ui/toggle_group"`).

      <.toggle_group id="format" type="multiple" value={@format} on_change="format"
                     label="Text formatting" variant="outline">
        <:item value="bold">Bold</:item>
        <:item value="italic">Italic</:item>
        <:item value="up" icon="arrow-up" label="Sort ascending" />
      </.toggle_group>

  Each `:item` is a button with `aria-pressed`. With `type="single"` pressing
  one releases the others, and pressing the pressed one again releases it; with
  `type="multiple"` each stays pressed until pressed again. The group is one tab
  stop, and the arrow keys move between its buttons without pressing them.

  An item can hold a Lucide icon (`icon`), shown before its text. An item with
  an icon and no text needs `label`, its accessible name: rendering one without
  raises `ArgumentError`. Keep `label` the same whatever the state: a screen
  reader already says whether the button is pressed.

  ## The value

  - `type="single"`: `value` is the pressed item's value or `nil`, and
    `on_change` receives `%{"id" => id, "value" => "bold"}` (or `nil`).
  - `type="multiple"`: `value` is a list, and `on_change` receives
    `%{"id" => id, "value" => ["bold", "italic"]}`, in the items' order.
  - The server owns `value`. Changing it presses other buttons without an event
    coming back. Without `on_change` the server is not told.
  - Values are compared as strings; atoms are accepted.

  The wrapper is `phx-update="ignore"`, so a patch never strips what UI SDK
  wrote. When the items change (other values, labels, icons or text), the
  wrapper's id carries a short hash of them, so LiveView mounts the group again.
  A change of `value` alone does not remount it.

  ## Keyboard

  Pattern: Toolbar

  | Key | Action |
  |---|---|
  | `Tab` | Moves focus into the group, onto the first pressed button (or the first button), and out of it |
  | `ArrowRight`, `ArrowLeft` | Move focus to the next or previous button, without pressing it. Focus wraps at both ends |
  | `Home`, `End` | Move focus to the first or last button |
  | `Enter`, `Space` | Press or release the focused button |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.SDK, only: [sdk_root: 1]

  @moja_ui_name "toggle_group"
  @default_size MojaUI.default(:size, "default")

  # Class strings of the shadcn/ui new-york v4 `toggle` (toggleVariants) and
  # `toggle-group` registry items, in order. Changed on purpose:
  # - Radix's `data-[state=on]` is UI SDK's `data-pressed`, written on the
  #   button. A disabled item stays focusable in a group, so UI SDK marks it
  #   `data-disabled` with `aria-disabled`; both are styled.
  # - The focus ring follows D7 (CONVENTIONS.md, "Focus"): `outline-none
  #   focus-visible:border-ring focus-visible:ring-[3px] focus-visible:ring-ring/50`
  #   are gone.
  # - shadcn's item rounds `first:` and `last:` when the spacing is 0. Each
  #   button sits alone inside its `ui-toggle` (display: contents), so the
  #   first and last are picked through the `ui-toggle` around them, and with
  #   logical sides (`rounded-s-md`, `rounded-e-md`, `border-s`).
  # - No `spacing`: the items always touch, as shadcn's default.
  @item [
    "inline-flex items-center justify-center gap-2 rounded-md text-sm font-medium whitespace-nowrap " <>
      "transition-[color,background-color,box-shadow] duration-(--motion-fast) ease-enter hover:bg-muted hover:text-muted-foreground " <>
      "disabled:pointer-events-none disabled:opacity-50 " <>
      "data-disabled:pointer-events-none data-disabled:opacity-50 " <>
      "aria-invalid:border-destructive aria-invalid:ring-destructive/20 " <>
      "data-pressed:bg-accent data-pressed:text-accent-foreground " <>
      "dark:aria-invalid:ring-destructive/40 " <>
      "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4"
  ]

  @variants %{
    "default" => "bg-transparent",
    "outline" =>
      "border border-input bg-transparent shadow-xs hover:bg-accent hover:text-accent-foreground"
  }

  @sizes %{
    "default" => "h-9 min-w-9 px-2",
    "sm" => "h-8 min-w-8 px-1.5",
    "lg" => "h-10 min-w-10 px-2.5"
  }

  @in_group "w-auto min-w-0 shrink-0 px-3 focus:z-10 focus-visible:z-10 " <>
              "rounded-none shadow-none [ui-toggle:first-child>&]:rounded-s-md " <>
              "[ui-toggle:last-child>&]:rounded-e-md"

  @outline_in_group "border-s-0 [ui-toggle:first-child>&]:border-s"

  attr :id, :string,
    required: true,
    doc:
      "The group's id, sent in every `on_change`. The wrapper adds a hash when the items change."

  attr :type, :string,
    default: "single",
    values: ~w(single multiple),
    doc: "`single`: at most one button pressed. `multiple`: any number."

  attr :value, :any,
    default: nil,
    doc:
      "The pressed item's value (`single`, or `nil`) or a list of values (`multiple`). " <>
        "The server owns it; changing it sends no event back."

  attr :on_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person presses a button: `%{"id" => id, "value" => value}`.|

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."

  attr :label, :string,
    default: nil,
    doc: "The group's name for assistive technology (`aria-label`), such as \"Text formatting\"."

  attr :variant, :string,
    default: "default",
    values: ~w(default outline),
    doc: "`default`: plain buttons. `outline`: bordered buttons joined into one bar."

  attr :size, :string, default: @default_size, values: ~w(default sm lg)
  attr :disabled, :boolean, default: false, doc: "No button can be pressed. They stay focusable."
  attr :class, :any, default: nil, doc: "Merged onto the group."
  attr :rest, :global, doc: "Spread on the wrapper."

  slot :item, required: true, doc: "One toggle button. Its inner block is its text." do
    attr :value, :any, required: true, doc: "Identifies the item in the group's value."

    attr :label, :string,
      doc: "The button's accessible name (`aria-label`). Required for an item with no text."

    attr :icon, :string, doc: "A Lucide icon name, shown before the text (`<.icon>`)."
    attr :disabled, :boolean, doc: "This button cannot be pressed. It stays focusable."
    attr :class, :any, doc: "Merged onto the button."
  end

  def toggle_group(assigns) do
    choice!(:type, assigns.type, ~w(single multiple))
    choice!(:variant, assigns.variant, Map.keys(@variants))
    choice!(:size, assigns.size, Map.keys(@sizes))
    Enum.each(assigns.item, &check_label!(&1, assigns.id))
    pressed = pressed(assigns.value, assigns.type)

    assigns =
      assigns
      |> assign(:pressed, pressed)
      |> assign(:item_classes, item_classes(assigns.variant, assigns.size))
      |> assign(:attr_key, attr_key(assigns))

    ~H"""
    <% rendered = for item <- @item, do: {item, item.inner_block && render_slot(item)} %>
    <.sdk_root
      id={@id}
      remount={{@attr_key, texts(rendered)}}
      strategy="ignore"
      value={@pressed}
      on_change={@on_change}
      target={@target}
      class="contents"
      data-moja-single={@type == "single"}
      {@rest}
    >
      <ui-toggle-group
        data-moja-el
        id={@id}
        multiple={@type == "multiple"}
        disabled={@disabled}
        default-value={Enum.join(@pressed, ",")}
        aria-label={@label}
        data-variant={@variant}
        data-size={@size}
        class={cn(["group/toggle-group flex w-fit items-center rounded-md", @class])}
      >
        <ui-toggle
          :for={{item, inner} <- rendered}
          value={to_s(item.value)}
          disabled={item[:disabled] || false}
        >
          <button
            type="button"
            aria-label={item[:label]}
            aria-pressed={to_string(to_s(item.value) in @pressed)}
            data-pressed={to_s(item.value) in @pressed}
            class={cn([@item_classes, item[:class]])}
          >
            <ui-toggle-icon :if={item[:icon]}><.icon name={item[:icon]} /></ui-toggle-icon>
            {inner}
          </button>
        </ui-toggle>
      </ui-toggle-group>
    </.sdk_root>
    """
  end

  defp item_classes(variant, size) do
    cn([
      @item,
      Map.fetch!(@variants, variant),
      Map.fetch!(@sizes, size),
      @in_group,
      variant == "outline" && @outline_in_group
    ])
  end

  defp choice!(name, value, allowed) do
    unless value in allowed do
      raise ArgumentError,
            "toggle_group: unknown #{name} #{inspect(value)}, expected one of #{inspect(allowed)}"
    end
  end

  # An item with no text of its own shows only its icon, so it needs a name.
  defp check_label!(item, id) do
    if is_nil(item[:inner_block]) and is_nil(item[:label]) do
      raise ArgumentError,
            "toggle_group #{inspect(id)}: the item with value #{inspect(item.value)} has no text, " <>
              "so it needs a `label` (its accessible name)"
    end
  end

  # The pressed values as strings, always a list: UI SDK's group value is an
  # array whatever the type, and the runtime sends a single group's first
  # value back as a plain string (`data-moja-single`).
  defp pressed(nil, _type), do: []
  defp pressed(values, "multiple") when is_list(values), do: Enum.map(values, &to_s/1)
  defp pressed([value | _], "single"), do: [to_s(value)]
  defp pressed([], "single"), do: []
  defp pressed(value, _type), do: [to_s(value)]

  # What is rendered inside the ignored wrapper, without the value: a new item,
  # label, icon or text remounts the group, a new value does not.
  defp attr_key(assigns) do
    items =
      for item <- assigns.item,
          do: {to_s(item.value), item[:label], item[:icon], item[:disabled], item[:class]}

    {assigns.type, assigns.variant, assigns.size, assigns.disabled, assigns.label, assigns.class,
     items}
  end

  defp texts(rendered) do
    for {_item, inner} <- rendered,
        do: inner && inner |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary()
  end

  defp to_s(value) when is_binary(value), do: value
  defp to_s(value), do: to_string(value)
end
