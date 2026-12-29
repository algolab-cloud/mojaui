defmodule MojaUI.Components.Textarea do
  @moduledoc """
  A multi-line text field.

  Markup only, no JavaScript. It renders a native `<textarea>`, so the browser's
  own editing, spell-check, resizing and keyboard behaviour all work. It names
  no APG pattern.

  The box is shadcn's: `min-h-16 w-full rounded-md border border-input
  bg-transparent px-3 py-2 shadow-xs`, with the same border, radius and padding as
  `input`. It grows with its text (`field-sizing-content`) in the browsers that
  support it (Chrome and Edge 123 and later) and keeps its `rows` elsewhere.

  Pass `field={@form[:bio]}` and the id, name and value come from the form field.
  When the field has been used and has errors, the textarea gets
  `aria-invalid="true"` and the destructive border. Inside `<.field>` the label,
  the description and the error text are wired for you:

      <.field :let={c} field={@form[:bio]} label="Bio">
        <.textarea {c} rows="4" />
      </.field>

  A bare textarea needs a name for assistive technology: a `<.label for={id}>`, or
  `aria-label` in the attributes.

  `variant` is the look of the box: `outline` (a border, the default), `filled` (a
  grey ground) or `underline` (one line below). `size` is `sm`, `default` or `lg`.
  The names are the same on `input`, `textarea`, `native_select`, `number_input`,
  `password_input` and `phone_input`, so the fields of one form can match. On a textarea
  `size` changes the least height and the space inside.

  `counter` shows how many characters are used, under the box, as "12 / 200" with a
  `maxlength` and as "12" without. The server counts, so the form needs a
  `phx-change`. From nine tenths of the limit the number turns darker and heavier.
  The words "12 of 200 characters" are part of the textarea's description when it has
  an `id`.

  `resize` is what a person can drag: `auto` leaves it to the browser, `vertical` only
  the height, `none` nothing. The box grows with its text up to the `max-h-*` you
  give in `class`.

  Focus: a text field keeps `outline-none` and draws an inset 1.5 px ring in the
  full-strength `--ring` colour, as `input` does, instead of shadcn's half-opacity
  3 px ring, which fails the 3:1 contrast WCAG asks of a focus indicator.

  ## Keyboard

  Pattern: none

  No keys of its own. The browser's text editing keys apply.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "textarea"
  @default_size MojaUI.default(:size, "default")

  # The class string of the shadcn/ui new-york v4 `textarea` registry item, in
  # order, with the text-field focus recipe in place of its focus classes.
  @base "flex field-sizing-content min-h-16 w-full rounded-md border border-input " <>
          "bg-transparent px-3 py-2 text-base shadow-xs transition-[color,box-shadow] " <>
          "outline-none placeholder:text-muted-foreground " <>
          "focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring " <>
          "disabled:cursor-not-allowed disabled:opacity-50 " <>
          "aria-invalid:border-destructive aria-invalid:ring-destructive/20 " <>
          "aria-invalid:focus-visible:ring-destructive md:text-sm dark:bg-input/30 " <>
          "dark:aria-invalid:ring-destructive/40"

  @styles [
    base: @base,
    variants: [
      size: %{
        "default" => "",
        "sm" => "min-h-14 px-2.5 py-1.5",
        "lg" => "min-h-20 px-4 py-2.5 md:text-base"
      },
      variant: %{
        "outline" => "",
        "filled" => "border-transparent bg-muted shadow-none dark:bg-input/50",
        "underline" =>
          "rounded-b-none border-x-0 border-t-0 border-muted-foreground px-1 shadow-none dark:bg-transparent"
      },
      resize: %{"auto" => "", "vertical" => "resize-y", "none" => "resize-none"}
    ],
    defaults: [variant: "outline", size: @default_size, resize: "auto"]
  ]

  attr :id, :string, default: nil
  attr :name, :string, doc: "The name the browser sends. With `field`, it comes from the field."
  attr :value, :any, doc: "The current text. With `field`, it comes from the field."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:bio]`. Gives id, name, value and `aria-invalid`."

  attr :variant, :string,
    default: "outline",
    values: ~w(outline filled underline),
    doc:
      "The look of the box: `outline` has a border, `filled` a grey ground and `underline` " <>
        "one line below. The same names on every text field."

  attr :size, :string,
    default: @default_size,
    values: ~w(default sm lg),
    doc: "The least height and the space inside."

  attr :resize, :string,
    default: "auto",
    values: ~w(auto vertical none),
    doc: "What a person can drag: as the browser has it, the height only, or nothing."

  attr :counter, :boolean,
    default: false,
    doc: "Shows the number of characters under the box, and the `maxlength` when there is one."

  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil, doc: "Merged after the base classes, so the caller wins."

  attr :rest, :global,
    include:
      ~w(autocomplete cols form maxlength minlength placeholder readonly required rows wrap),
    doc:
      "Spread on the `textarea`: `rows`, `maxlength`, `placeholder`, `aria-*` (such as " <>
        "`aria-describedby`), `phx-*`."

  def textarea(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> textarea()
  end

  def textarea(%{counter: true} = assigns) do
    # A browser counts a line break once for `maxlength`, and sends it as two characters.
    count = assigns[:value] |> to_string() |> String.replace("\r\n", "\n") |> String.length()
    limit = limit(assigns.rest[:maxlength])
    count_id = assigns.id && "#{assigns.id}-count"

    rest =
      if count_id,
        do: Map.update(assigns.rest, :"aria-describedby", count_id, &join_ids(&1, count_id)),
        else: assigns.rest

    assigns =
      assigns
      |> assign(:control, assigns |> Map.drop([:counter, :__changed__]) |> Map.put(:rest, rest))
      |> assign(:count, count)
      |> assign(:limit, limit)
      |> assign(:count_id, count_id)
      |> assign(:near, limit != nil and count * 10 >= limit * 9)

    ~H"""
    <div data-slot="textarea-wrapper" class="grid w-full gap-1.5">
      <.textarea_control {@control} />
      <p
        data-slot="textarea-count"
        data-near={@near && "true"}
        class="text-end text-xs text-muted-foreground tabular-nums transition-colors data-[near=true]:font-medium data-[near=true]:text-foreground"
      >
        <span aria-hidden="true">{if @limit, do: "#{@count} / #{@limit}", else: @count}</span>
        <span id={@count_id} class="sr-only">{count_text(@count, @limit)}</span>
      </p>
    </div>
    """
  end

  def textarea(assigns), do: textarea_control(assigns)

  defp textarea_control(assigns) do
    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:value, fn -> nil end)
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))

    ~H"""
    <textarea
      id={@id}
      name={@name}
      disabled={@disabled}
      data-slot="textarea"
      class={@classes}
      {@rest}
    >{Phoenix.HTML.Form.normalize_value("textarea", @value)}</textarea>
    """
  end

  defp count_text(count, nil),
    do: dngettext("moja_ui", "%{count} character", "%{count} characters", count, count: count)

  defp count_text(count, limit),
    do: dgettext("moja_ui", "%{count} of %{limit} characters", count: count, limit: limit)

  defp join_ids(nil, id), do: id
  defp join_ids(ids, id), do: "#{ids} #{id}"

  defp limit(value) when is_integer(value), do: value

  defp limit(value) when is_binary(value) do
    case Integer.parse(value) do
      {limit, _rest} -> limit
      :error -> nil
    end
  end

  defp limit(_value), do: nil

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")
end
