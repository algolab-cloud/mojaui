defmodule MojaUI.Components.RadioGroup do
  @moduledoc """
  A set of radio buttons where one can be chosen.

  Markup only, no JavaScript. It renders native `<input type="radio">` elements
  that share one `name`, inside a `role="radiogroup"` element, so the browser
  does the work: Tab enters the group at the chosen radio, the arrow keys move
  to the next or previous radio and choose it, and the group submits as one
  value. The dot is a Lucide `circle` that CSS shows when the radio is
  `:checked`.

  The radio is shadcn's: `size-4 rounded-full border shadow-xs`, with
  a `size-2` filled dot. `orientation` is `vertical` (`grid gap-3`) or
  `horizontal` (a wrapping row).

      <.radio_group id="plan" name="plan" value="pro" aria-label="Plan">
        <:item value="free" label="Free" />
        <:item value="pro" label="Pro" description="Billed each month." />
        <:item value="team" label="Team" disabled />
      </.radio_group>

  For items that need their own markup, use the group's inner block. It receives
  the map a `radio_group_item/1` needs; spread it and add the item's `value` and
  `id`:

      <.radio_group :let={g} id="plan" name="plan" value="pro" aria-label="Plan">
        <div class="flex items-center gap-3">
          <.radio_group_item {g} value="free" id="plan-free" />
          <.label for="plan-free">Free</.label>
        </div>
      </.radio_group>

  `variant="card"` draws each item as a card that can be pressed anywhere, with an
  optional `icon` on it, and marks the chosen one with its border and ground. With
  `orientation="horizontal"` the cards share the width and wrap. `size` is `sm`,
  `default` or `lg`.

      <.radio_group id="send" name="send" value="sms" variant="card" aria-label="Send by">
        <:item value="sms" icon="phone" label="SMS" description="Arrives at once." />
        <:item value="email" icon="mail" label="Email" description="With the receipt." />
      </.radio_group>

  Pass `field={@form[:plan]}` and the id, name and chosen value come from the form
  field. When the field has been used and has errors, the group and every radio get
  `aria-invalid="true"`. Inside `<.field>`, spread the map on the group, and name
  it with the field's label, since a `<label for>` cannot point at a group:

      <.field :let={c} field={@form[:plan]} label="Plan">
        <.radio_group {c} aria-labelledby={"\#{c.id}-label"}>
          <:item value="free" label="Free" />
        </.radio_group>
      </.field>

  Without `name`, the radios share the group's `id` as their name, so the arrow
  keys still move between them.

  ## Keyboard

  Pattern: Radio Group

  | Key | Action |
  |---|---|
  | `Tab`, `Shift+Tab` | Moves focus into the group, to the chosen radio (or the first), and out |
  | `ArrowDown`, `ArrowRight` | Moves to the next radio and chooses it |
  | `ArrowUp`, `ArrowLeft` | Moves to the previous radio and chooses it |
  | `Space` | Chooses the focused radio when none is chosen |
  """
  use MojaUI.Component

  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Label, only: [label: 1]

  @moja_ui_name "radio_group"

  # The class strings of the shadcn/ui new-york v4 `radio-group` registry item.
  # Removed on purpose (CONVENTIONS.md, "Focus"): `outline-none`,
  # `focus-visible:border-ring`, `focus-visible:ring-[3px]` and
  # `focus-visible:ring-ring/50`. Added: `appearance-none`, so the native radio
  # can be drawn.
  # Changed: `border-muted-foreground` for `border-input`, whose outline was 1.26:1.
  @item "peer aspect-square size-4 shrink-0 appearance-none rounded-full border border-muted-foreground " <>
          "text-primary shadow-xs transition-[color,box-shadow] " <>
          "disabled:cursor-not-allowed disabled:opacity-50 " <>
          "aria-invalid:border-destructive aria-invalid:ring-destructive/20 " <>
          "dark:bg-input/30 dark:aria-invalid:ring-destructive/40"

  @dot "pointer-events-none absolute inset-0 m-auto invisible size-2 scale-0 fill-primary " <>
         "transition-[scale,visibility] duration-(--motion-base) ease-enter " <>
         "peer-checked:visible peer-checked:scale-100"

  @item_sizes %{"default" => "", "sm" => "size-3.5", "lg" => "size-5"}
  @dot_sizes %{"default" => "", "sm" => "size-1.5", "lg" => "size-2.5"}

  @card "flex items-start gap-3 rounded-lg border p-4 leading-normal " <>
          "transition-colors has-[:checked]:border-primary has-[:checked]:bg-muted/50 " <>
          "has-[[aria-invalid=true]]:border-destructive has-disabled:cursor-not-allowed " <>
          "has-disabled:opacity-50 has-disabled:[&_input]:opacity-100"

  @card_sizes %{"default" => "", "sm" => "gap-2.5 rounded-md p-3", "lg" => "gap-4 p-5"}

  @card_columns "grid items-stretch grid-cols-[repeat(auto-fit,minmax(min(11rem,100%),1fr))] gap-3"

  @styles [
    base: "",
    variants: [
      orientation: %{
        "vertical" => "grid gap-3",
        "horizontal" => "flex flex-wrap items-center gap-x-6 gap-y-3"
      }
    ],
    defaults: [orientation: "vertical"]
  ]

  attr :id, :string,
    default: nil,
    doc: "Required unless `field` is given. Item ids derive from it."

  attr :name, :string, doc: "The name the radios share. With `field`, it comes from the field."

  attr :value, :any,
    doc: "The chosen value (compared as a string). With `field`, it comes from the field."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:plan]`. Gives id, name, value and `aria-invalid`."

  attr :orientation, :string, default: "vertical", values: ~w(vertical horizontal)

  attr :variant, :string,
    default: "default",
    values: ~w(default card),
    doc: "`card` draws each `:item` as a card that can be pressed anywhere."

  attr :size, :string,
    default: "default",
    values: ~w(default sm lg),
    doc: "The radio: 16 px, 14 px or 20 px. On a card also the space inside."

  attr :disabled, :boolean, default: false, doc: "Disables every radio in the group."
  attr :class, :any, default: nil, doc: "Merged after the base classes, on the group."

  attr :rest, :global,
    doc: "Spread on the group: `aria-label` or `aria-labelledby` (one is required), `phx-*`."

  slot :item,
    doc: "One radio with its label." do
    attr :value, :string, required: true, doc: "What the radio submits when chosen."
    attr :id, :string, doc: "Defaults to the group's id and the value."
    attr :label, :string, doc: "The visible name of the radio."
    attr :description, :string, doc: "Help text under the label."
    attr :icon, :string, doc: "An icon before the text. For `variant=\"card\"`."
    attr :disabled, :boolean
    attr :class, :any, doc: "Merged after the base classes, on the item's row."
  end

  slot :inner_block,
    doc:
      "Items with their own markup. `:let` receives the map to spread on each " <>
        "`radio_group_item/1`."

  def radio_group(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> radio_group()
  end

  def radio_group(assigns) do
    id =
      assigns.id ||
        raise ArgumentError,
              "<.radio_group> needs either `field` or `id`, so its items can have ids"

    name = assigns[:name] || id
    invalid? = assigns.rest[:"aria-invalid"] in ["true", true]

    assigns =
      assigns
      |> assign(:id, id)
      |> assign(:name, name)
      |> assign(:selected, assigns[:value])
      |> assign(:invalid, invalid?)
      |> assign(
        :classes,
        cn([
          variants(@styles, assigns),
          (assigns.variant == "card" and assigns.orientation == "horizontal") && @card_columns,
          assigns.class
        ])
      )
      |> assign(:card, cn([@card, Map.fetch!(@card_sizes, assigns.size)]))
      |> assign(:control, %{
        name: name,
        selected: assigns[:value],
        disabled: assigns.disabled,
        invalid: invalid?,
        size: assigns.size
      })

    ~H"""
    <div
      role="radiogroup"
      id={@id}
      data-slot="radio-group"
      data-orientation={@orientation}
      aria-disabled={@disabled && "true"}
      class={@classes}
      {@rest}
    >
      <.label
        :for={item <- if(@variant == "card", do: @item, else: [])}
        for={item_id(@id, item)}
        data-slot="radio-group-card"
        class={cn([@card, item[:class]])}
      >
        <.icon :if={item[:icon]} name={item.icon} class="mt-0.5 size-4 text-muted-foreground" />
        <span class="grid min-w-0 flex-1 gap-1">
          <span id={"#{item_id(@id, item)}-label"} class="text-sm leading-tight font-medium">
            {item[:label]}
          </span>
          <span
            :if={item[:description]}
            id={"#{item_id(@id, item)}-description"}
            class="text-sm leading-normal font-normal text-muted-foreground"
          >
            {item.description}
          </span>
        </span>
        <.radio_group_item
          {@control}
          id={item_id(@id, item)}
          value={item.value}
          disabled={@disabled || item[:disabled] || false}
          aria-labelledby={"#{item_id(@id, item)}-label"}
          aria-describedby={item[:description] && "#{item_id(@id, item)}-description"}
        />
      </.label>
      <div
        :for={item <- if(@variant == "card", do: [], else: @item)}
        data-slot="radio-group-row"
        class={cn(["flex items-start gap-3", item[:class]])}
      >
        <.radio_group_item
          {@control}
          id={item_id(@id, item)}
          value={item.value}
          disabled={@disabled || item[:disabled] || false}
          aria-describedby={item[:description] && "#{item_id(@id, item)}-description"}
        />
        <div :if={item[:label] || item[:description]} class="grid gap-1.5">
          <.label :if={item[:label]} for={item_id(@id, item)}>{item.label}</.label>
          <p
            :if={item[:description]}
            id={"#{item_id(@id, item)}-description"}
            class="text-sm leading-normal text-muted-foreground"
          >
            {item.description}
          </p>
        </div>
      </div>
      {render_slot(@inner_block, @control)}
    </div>
    """
  end

  attr :id, :string, default: nil
  attr :name, :string, doc: "The name the group's radios share. From the group's map."
  attr :value, :any, required: true, doc: "What this radio submits when chosen."

  attr :selected, :any,
    default: nil,
    doc: "The group's chosen value. This radio is checked when it equals `value`."

  attr :checked, :boolean,
    default: nil,
    doc: "Overrides the comparison of `selected` with `value`."

  attr :invalid, :boolean,
    default: false,
    doc: "Sets `aria-invalid=\"true\"`. From the group's map."

  attr :size, :string,
    default: "default",
    values: ~w(default sm lg),
    doc: "16 px, 14 px or 20 px. From the group's map."

  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil, doc: "Merged after the base classes, on the `input`."

  attr :rest, :global,
    include: ~w(form required),
    doc: "Spread on the `input`: `aria-*` (such as `aria-describedby`), `phx-*`."

  def radio_group_item(assigns) do
    checked =
      if assigns.checked != nil,
        do: assigns.checked,
        else: assigns.selected != nil and to_string(assigns.selected) == to_string(assigns.value)

    assigns =
      assigns
      |> assign(:is_checked, checked)
      |> assign(:box, Map.fetch!(@item_sizes, assigns.size))
      |> assign(:dot, cn([@dot, Map.fetch!(@dot_sizes, assigns.size)]))
      |> then(&assign(&1, :classes, cn([@item, &1.box, &1.class])))

    ~H"""
    <span
      data-slot="radio-group-item-wrapper"
      class={cn(["relative inline-flex size-4 shrink-0 mt-px", @box])}
    >
      <input
        type="radio"
        id={@id}
        name={@name}
        value={@value}
        checked={@is_checked}
        disabled={@disabled}
        aria-invalid={@invalid && "true"}
        data-slot="radio-group-item"
        class={@classes}
        {@rest}
      />
      <.icon name="circle" class={@dot} />
    </span>
    """
  end

  defp item_id(group_id, item), do: item[:id] || "#{group_id}-#{item.value}"

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")
end
