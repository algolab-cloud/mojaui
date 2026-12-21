defmodule MojaUI.Components.Switch do
  @moduledoc """
  A switch that turns one setting on or off.

  Class A: markup only, no JavaScript. It renders a native
  `<input type="checkbox" role="switch">`, so Space toggles it, a form submits it,
  and a screen reader announces "switch, on" or "switch, off". The track is the
  input itself (`appearance-none`, `rounded-full`) and the thumb is a sibling that
  CSS moves when the input is `:checked`.

  The box is shadcn's: `h-[1.15rem] w-8` (`size="sm"`: `h-3.5 w-6`), `bg-primary`
  when on and grey when off. The thumb moves the other way in `dir="rtl"`.

  Pass `field={@form[:notifications]}` and the id, name and state come from the
  form field. A switch is a boolean field, so it sends `"false"` from a hidden
  input first, as Phoenix's `<.input type="checkbox">` does. Inside `<.field>` the
  label, description and error text are wired for you:

      <.field :let={c} field={@form[:notifications]} label="Notifications" orientation="horizontal">
        <.switch {c} />
      </.field>

  `checked` is the state. When it is not given, `value` is read as the form's
  value: `true` and `"true"` turn the switch on.

  A switch with no visible text next to it needs a name: a `<.label for={id}>`,
  `<.field>`, or `aria-label` in the attributes.

  ## Keyboard

  Pattern: Switch

  | Key | Action |
  |---|---|
  | `Space` | Turns the switch on or off |
  """
  use MojaUI.Component

  @moja_ui_name "switch"

  # The class strings of the shadcn/ui new-york v4 `switch` registry item, in
  # order. The Radix `data-[state=*]` classes are `checked:` and `peer-checked:`,
  # and the thumb is a sibling of the input, not a child. The thumb's offset is
  # logical (`start-px`, and a flipped travel under `rtl:`). Removed on purpose
  # (CONVENTIONS.md, "Focus"): `outline-none`, `focus-visible:border-ring`,
  # `focus-visible:ring-[3px]` and `focus-visible:ring-ring/50`. The track's
  # `transition-all` is narrowed to colours and shadow, or the global focus
  # outline would animate its width in. Changed: the track when off is
  # `muted-foreground` for `input`, which was 1.26:1 (docs/decisions/Q2-control-contrast.md).
  @styles [
    base:
      "peer inline-flex shrink-0 appearance-none items-center rounded-full border " <>
        "border-transparent bg-muted-foreground/80 shadow-xs transition-[color,background-color,border-color,box-shadow] " <>
        "disabled:cursor-not-allowed disabled:opacity-50 " <>
        "aria-invalid:border-destructive aria-invalid:ring-destructive/20 " <>
        "checked:bg-primary dark:bg-muted-foreground/65 dark:checked:bg-primary " <>
        "dark:aria-invalid:ring-destructive/40",
    variants: [
      size: %{
        "default" => "h-[1.15rem] w-8",
        "sm" => "h-3.5 w-6"
      }
    ],
    defaults: [size: "default"]
  ]

  @thumb_base "pointer-events-none absolute start-px top-1/2 block -translate-y-1/2 rounded-full " <>
                "bg-background ring-0 transition-transform " <>
                "dark:bg-foreground dark:peer-checked:bg-primary-foreground"

  @thumb_sizes %{
    "default" =>
      "size-4 peer-checked:translate-x-[calc(100%-2px)] rtl:peer-checked:-translate-x-[calc(100%-2px)]",
    "sm" =>
      "size-3 peer-checked:translate-x-[calc(100%-2px)] rtl:peer-checked:-translate-x-[calc(100%-2px)]"
  }

  attr :id, :string, default: nil
  attr :name, :string, doc: "The name the browser sends. With `field`, it comes from the field."

  attr :value, :any,
    doc:
      "The form's value: `true` or `\"true\"` turns the switch on. With `field`, it comes " <>
        "from the field."

  attr :field, Phoenix.HTML.FormField,
    doc:
      "A form field, such as `@form[:notifications]`. Gives id, name, state and `aria-invalid`."

  attr :checked, :any,
    default: nil,
    doc: "The state. When `nil`, it is read from `value`."

  attr :size, :string, default: "default", values: ~w(default sm)

  attr :hidden_input, :boolean,
    default: true,
    doc: "Send `\"false\"` from a hidden input when the switch is off, as Phoenix does."

  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil, doc: "Merged after the base classes, on the `input`."

  attr :rest, :global,
    include: ~w(autocomplete form required),
    doc: "Spread on the `input`: `aria-*` (such as `aria-label`), `phx-*`."

  def switch(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> switch()
  end

  def switch(assigns) do
    name = assigns[:name]

    checked =
      if assigns.checked != nil,
        do: assigns.checked,
        else: assigns[:value] in [true, "true", "on"]

    assigns =
      assigns
      |> assign(:name, name)
      |> assign(:is_checked, checked)
      |> assign(:hidden, assigns.hidden_input and name != nil)
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))
      |> assign(:thumb, cn([@thumb_base, Map.fetch!(@thumb_sizes, assigns.size)]))

    ~H"""
    <span
      data-slot="switch-wrapper"
      class="relative inline-flex shrink-0 group-data-[orientation=horizontal]/field:order-first"
    >
      <input :if={@hidden} type="hidden" name={@name} value="false" disabled={@disabled} />
      <input
        type="checkbox"
        role="switch"
        id={@id}
        name={@name}
        value="true"
        checked={@is_checked}
        disabled={@disabled}
        data-slot="switch"
        data-size={@size}
        class={@classes}
        {@rest}
      />
      <span data-slot="switch-thumb" class={@thumb}></span>
    </span>
    """
  end

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")
end
