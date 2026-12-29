defmodule MojaUI.Components.Input do
  @moduledoc """
  A single-line text field.

  Markup only, no JavaScript. It renders a native `<input>`, so the browser's
  own editing, autofill, validation and keyboard behaviour all work. It names no
  APG pattern.

  `type` is one of the text-like types (`text`, `email`, `password`, `number`,
  `search`, `tel`, `url`, `date`, `time`, `datetime-local`, `file`). A select, a
  checkbox or a multi-line field is its own component.

  The box is shadcn's: `h-9 w-full rounded-md border border-input bg-transparent
  px-3 py-1 shadow-xs`, the same box as a select trigger, so the two line up in
  one column. `size="sm"` gives `h-8`.

  `variant` is the look of the box: `outline` (a border, the default), `filled` (a
  grey ground) or `underline` (one line below). `size` is `sm`, `default` or `lg`.
  The names are the same on `input`, `textarea`, `native_select`, `number_input`,
  `password_input` and `phone_input`, so the fields of one form can match.

  Pass `field={@form[:email]}` and the id, name and value come from the form
  field. When the field has been used and has errors, the input gets
  `aria-invalid="true"` and the destructive border. Inside `<.field>` the label,
  the description and the error text are wired for you:

      <.field :let={c} field={@form[:email]} label="Email">
        <.input {c} type="email" autocomplete="email" />
      </.field>

  A bare input needs a name for assistive technology: a `<.label for={id}>`, or
  `aria-label` in the attributes.

  Focus: a text field keeps `outline-none` and draws an inset 1.5 px ring in the
  full-strength `--ring` colour, instead of shadcn's half-opacity 3 px ring,
  which fails the 3:1 contrast WCAG asks of a focus indicator.

  ## Keyboard

  Pattern: none

  No keys of its own. The browser's text editing keys apply.
  """
  use MojaUI.Component

  @moja_ui_name "input"
  @default_size MojaUI.default(:size, "default")

  @styles [
    base:
      "w-full min-w-0 rounded-md border border-input bg-transparent px-3 py-1 text-base " <>
        "shadow-xs transition-[color,box-shadow] outline-none " <>
        "selection:bg-primary selection:text-primary-foreground " <>
        "file:inline-flex file:border-0 file:bg-transparent file:text-sm file:font-medium " <>
        "file:text-foreground placeholder:text-muted-foreground " <>
        "disabled:pointer-events-none disabled:cursor-not-allowed disabled:opacity-50 " <>
        "md:text-sm dark:bg-input/30 " <>
        "focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring " <>
        "aria-invalid:border-destructive aria-invalid:ring-destructive/20 " <>
        "aria-invalid:focus-visible:ring-destructive dark:aria-invalid:ring-destructive/40",
    variants: [
      variant: %{
        "outline" => "",
        "filled" => "border-transparent bg-muted shadow-none dark:bg-input/50",
        "underline" =>
          "rounded-b-none border-x-0 border-t-0 border-muted-foreground px-1 shadow-none dark:bg-transparent"
      },
      size: %{
        "default" => "h-9 file:h-7",
        "sm" => "h-8 file:h-6",
        "lg" => "h-10 file:h-8 md:text-base"
      }
    ],
    defaults: [variant: "outline", size: @default_size]
  ]

  @types ~w(text email password number search tel url date time datetime-local file)

  attr :id, :string, default: nil
  attr :name, :string, doc: "The name the browser sends. With `field`, it comes from the field."

  attr :value, :any,
    doc: "The current value. With `field`, it comes from the field. Ignored for `type=\"file\"`."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:email]`. Gives id, name, value and `aria-invalid`."

  attr :type, :string, default: "text", values: @types

  attr :variant, :string,
    default: "outline",
    values: ~w(outline filled underline),
    doc:
      "The look of the box: `outline` has a border, `filled` a grey ground and `underline` " <>
        "one line below. The same names on every text field."

  attr :size, :string,
    default: @default_size,
    values: ~w(default sm lg),
    doc: "`default` is `h-9` (36 px), `sm` is `h-8` and `lg` is `h-10`."

  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil, doc: "Merged after the base classes, so the caller wins."

  attr :rest, :global,
    include: ~w(accept autocomplete form list max maxlength min minlength multiple pattern
                placeholder readonly required step),
    doc:
      "Spread on the `input`: `placeholder`, `autocomplete`, `aria-*` (such as " <>
        "`aria-describedby`), `phx-*`."

  def input(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> input()
  end

  def input(assigns) do
    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:value, fn -> nil end)
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))

    ~H"""
    <input
      type={@type}
      id={@id}
      name={@name}
      value={value(@type, @value)}
      disabled={@disabled}
      data-slot="input"
      class={@classes}
      {@rest}
    />
    """
  end

  # A file input cannot be given a value. The other types take the form's value
  # as Phoenix.HTML does (a `DateTime` for `datetime-local`, and so on).
  defp value("file", _value), do: nil
  defp value(type, value), do: Phoenix.HTML.Form.normalize_value(type, value)

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")
end
