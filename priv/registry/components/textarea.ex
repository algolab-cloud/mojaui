defmodule MojaUI.Components.Textarea do
  @moduledoc """
  A multi-line text field.

  Class A: markup only, no JavaScript. It renders a native `<textarea>`, so the
  browser's own editing, spell-check, resizing and keyboard behaviour all work. It
  names no APG pattern.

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

  A character counter needs the server: the browser tells it what was typed
  through `phx-change`, and it renders the count. See the "With a counter"
  example, which also sets `maxlength` so the browser stops typing at the limit.

  Focus: a text field keeps `outline-none` and draws an inset 1.5 px ring in the
  full-strength `--ring` colour, as `input` does, instead of shadcn's half-opacity
  3 px ring, which fails the 3:1 contrast WCAG asks of a focus indicator.

  ## Keyboard

  Pattern: none

  No keys of its own. The browser's text editing keys apply.
  """
  use MojaUI.Component

  @moja_ui_name "textarea"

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

  attr :id, :string, default: nil
  attr :name, :string, doc: "The name the browser sends. With `field`, it comes from the field."
  attr :value, :any, doc: "The current text. With `field`, it comes from the field."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:bio]`. Gives id, name, value and `aria-invalid`."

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

  def textarea(assigns) do
    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:value, fn -> nil end)
      |> assign(:classes, cn([@base, assigns.class]))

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

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")
end
