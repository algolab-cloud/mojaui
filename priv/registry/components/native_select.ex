defmodule MojaUI.Components.NativeSelect do
  @moduledoc """
  A select that is the browser's own `<select>`, drawn in shadcn's box.

  Markup only, no JavaScript, and the lightest way to choose one option from a
  list. It renders a native `<select>` with `appearance-none` and a Lucide
  `chevron-down` over its end edge, never the browser's arrow. The browser's own
  list opens on a click, and on a phone it is the system picker. Use `select`
  when the list needs search, icons or custom items; use this one when a native
  list is enough, a form must work without scripts, or the page must stay small.

  The box is the same as `input`'s and `select`'s trigger: `h-9 w-full
  rounded-md border border-input bg-transparent px-3 py-2 text-sm shadow-xs`, so
  the three line up in one column. `size="sm"` gives `h-8`.

  Give the options as `options`, in the forms `Phoenix.HTML.Form.options_for_select/2`
  takes: `["Apple", "Banana"]`, `[{"Apple", "apple"}]`, `[Apple: "apple"]`, or
  groups `[{"Fruit", [{"Apple", "apple"}]}]`. `prompt` adds an empty first option.
  Or write `<.native_select_option>` and `<.native_select_optgroup>` in the inner
  block.

      <.native_select id="fruit" name="fruit" value="banana" options={["Apple", "Banana"]} />

  `variant` is the look of the box: `outline` (a border, the default), `filled` (a
  grey ground) or `underline` (one line below). `size` is `sm`, `default` or `lg`.
  The names are the same on `input`, `textarea`, `native_select`, `number_input`,
  `password_input` and `phone_input`, so the fields of one form can match.

  Pass `field={@form[:fruit]}` and the id, name and chosen value come from the form
  field. When the field has been used and has errors, the select gets
  `aria-invalid="true"` and the destructive border. Inside `<.field>` the label,
  the description and the error text are wired for you:

      <.field :let={c} field={@form[:fruit]} label="Fruit">
        <.native_select {c} options={["Apple", "Banana"]} />
      </.field>

  `LiveViewTest`'s `form/3` can drive a native select as it drives any form
  control.

  ## Keyboard

  Pattern: none

  The browser's own select keys apply: the arrow keys change the chosen option,
  `Space` or `Alt+ArrowDown` opens the list, and typing a letter jumps to the
  matching option.
  """
  use MojaUI.Component

  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "native_select"

  # The class strings of the shadcn/ui new-york v4 `native-select` registry item,
  # in order. `pr-9` is `pe-9` and the icon's `right-3.5` is `end-3.5`. The
  # wrapper is `w-full`, where the registry item has `w-fit`, so a select and an
  # input in one column are the same box. Removed on purpose (CONVENTIONS.md,
  # "Focus"): `outline-none`, `focus-visible:border-ring`, `focus-visible:ring-[3px]`
  # and `focus-visible:ring-ring/50`.
  @wrapper "group/native-select relative w-full has-[select:disabled]:opacity-50"

  @select "h-9 w-full min-w-0 appearance-none rounded-md border border-input bg-transparent " <>
            "px-3 py-2 pe-9 text-sm shadow-xs transition-[color,box-shadow] " <>
            "selection:bg-primary selection:text-primary-foreground " <>
            "placeholder:text-muted-foreground " <>
            "disabled:pointer-events-none disabled:cursor-not-allowed " <>
            "data-[size=sm]:h-8 data-[size=sm]:py-1 dark:bg-input/30 dark:hover:bg-input/50 " <>
            "aria-invalid:border-destructive aria-invalid:ring-destructive/20 " <>
            "dark:aria-invalid:ring-destructive/40"

  # `sm` changes the box through shadcn's `data-[size=sm]:*` classes above, so its
  # variant is empty; it is here so an unknown size raises.
  @styles [
    base: @select,
    variants: [
      variant: %{
        "outline" => "",
        "filled" => "border-transparent bg-muted shadow-none dark:bg-input/50",
        "underline" =>
          "rounded-b-none border-x-0 border-t-0 border-muted-foreground ps-1 shadow-none dark:bg-transparent"
      },
      size: %{"default" => "", "sm" => "", "lg" => "h-10 text-base"}
    ],
    defaults: [variant: "outline", size: "default"]
  ]

  @option "bg-[Canvas] text-[CanvasText]"

  attr :id, :string, default: nil
  attr :name, :string, doc: "The name the browser sends. With `field`, it comes from the field."

  attr :value, :any,
    doc:
      "The chosen value, or a list of them with `multiple`. With `field`, it comes from the field."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:fruit]`. Gives id, name, value and `aria-invalid`."

  attr :options, :list,
    default: [],
    doc:
      "As `Phoenix.HTML.Form.options_for_select/2`: strings, `{label, value}`, a keyword " <>
        "list, or `{group, options}`."

  attr :prompt, :string,
    default: nil,
    doc: "Adds an empty first option with this text, such as \"Choose a fruit\"."

  attr :variant, :string,
    default: "outline",
    values: ~w(outline filled underline),
    doc:
      "The look of the box: `outline` has a border, `filled` a grey ground and `underline` " <>
        "one line below. The same names on every text field."

  attr :size, :string,
    default: "default",
    values: ~w(default sm lg),
    doc: "`default` is `h-9` (36 px), `sm` is `h-8` and `lg` is `h-10`."

  attr :multiple, :boolean, default: false
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil, doc: "Merged after the base classes, on the `select`."
  attr :wrapper_class, :any, default: nil, doc: "Merged after the wrapper's classes."

  attr :rest, :global,
    include: ~w(autocomplete form required),
    doc: "Spread on the `select`: `aria-*` (such as `aria-label`), `phx-*`."

  slot :inner_block,
    doc: "`native_select_option/1` and `native_select_optgroup/1`, after any `options`."

  def native_select(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn ->
      if assigns.multiple, do: field.name <> "[]", else: field.name
    end)
    |> assign_new(:value, fn -> field.value end)
    |> native_select()
  end

  def native_select(assigns) do
    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:value, fn -> nil end)
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))
      |> assign(:wrapper, cn([@wrapper, assigns.wrapper_class]))

    ~H"""
    <div data-slot="native-select-wrapper" class={@wrapper}>
      <select
        id={@id}
        name={@name}
        multiple={@multiple}
        disabled={@disabled}
        data-slot="native-select"
        data-size={@size}
        class={@classes}
        {@rest}
      >
        <option :if={@prompt} value="">{@prompt}</option>
        {Phoenix.HTML.Form.options_for_select(@options, @value)}
        {render_slot(@inner_block)}
      </select>
      <.icon
        :if={!@multiple}
        name="chevron-down"
        class="pointer-events-none absolute end-3.5 top-1/2 size-4 -translate-y-1/2 text-muted-foreground opacity-50 select-none"
        data-slot="native-select-icon"
      />
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(value disabled selected label)
  slot :inner_block, required: true

  def native_select_option(assigns) do
    assigns = assign(assigns, :classes, cn([@option, assigns.class]))

    ~H"""
    <option data-slot="native-select-option" class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </option>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(label disabled)
  slot :inner_block, required: true

  def native_select_optgroup(assigns) do
    assigns = assign(assigns, :classes, cn([@option, assigns.class]))

    ~H"""
    <optgroup data-slot="native-select-optgroup" class={@classes} {@rest}>
      {render_slot(@inner_block)}
    </optgroup>
    """
  end

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")
end
