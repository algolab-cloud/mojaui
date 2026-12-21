defmodule MojaUI.Components.Checkbox do
  @moduledoc """
  A box that is on or off, or neither (indeterminate).

  Class A: markup only, no JavaScript. It renders a native
  `<input type="checkbox">`, so Space toggles it, a form submits it, and a screen
  reader announces it with no help. The tick is a Lucide `check` icon that CSS
  shows when the input is `:checked` (`peer-checked:`).

  The box is shadcn's: `size-4 rounded-xs border shadow-xs`, with
  `bg-primary` and a tick when checked.

  Pass `field={@form[:terms]}` and the id, name and state come from the form
  field. A boolean field sends `"false"` from a hidden input first, so an
  unchecked box still reaches the server, as in Phoenix's own `<.input
  type="checkbox">`. Inside `<.field>` the label, description and error text are
  wired for you:

      <.field :let={c} field={@form[:terms]} label="Accept the terms" orientation="horizontal">
        <.checkbox {c} />
      </.field>

  ## State

  `checked` is the state. When it is not given, `value` is read as the form's
  value: `true` and `"true"` check the box. A `value` that is anything else is the
  string the box submits when checked, for a group of boxes that share a name
  (`name="roles[]" value="admin"`); give `checked` for those, or let a list
  `field` value decide. A group box sends no hidden `"false"`.

  ## Indeterminate

  `indeterminate` shows a dash instead of a tick and sets `data-indeterminate="true"`.
  HTML has no attribute for this state, only a script property, and ARIA's
  `aria-checked="mixed"` is not allowed on a native checkbox whose script property
  is not set (axe reports it). So a screen reader is told through the box's
  description instead: "Partly selected" (`dgettext`), joined to the box's own
  `aria-describedby`. An `id` is required for it. The server owns the state:
  render it from your own data (a "select all" box over some selected rows) and
  update it from `phx-click` or `phx-change`. After a click the browser has
  toggled the box, so a box that stays indeterminate until the server answers
  can briefly show a stale dash.

  A checkbox with no visible text next to it needs a name: a `<.label for={id}>`,
  `<.field>`, or `aria-label` in the attributes.

  ## Keyboard

  Pattern: Checkbox

  | Key | Action |
  |---|---|
  | `Space` | Toggles the box |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "checkbox"

  # The class string of the shadcn/ui new-york v4 `checkbox` registry item, in
  # order, with `rounded-xs` for `rounded-[4px]`, `appearance-none` so the native
  # box can be drawn, and the Radix `data-[state=checked]:*` classes as `checked:*`.
  # Removed on purpose (CONVENTIONS.md, "Focus"): `outline-none`,
  # `focus-visible:border-ring`, `focus-visible:ring-[3px]` and
  # `focus-visible:ring-ring/50`.
  # Changed: `border-muted-foreground` for `border-input`, whose outline was 1.26:1
  # (docs/decisions/Q2-control-contrast.md).
  @base "peer size-4 shrink-0 appearance-none rounded-xs border border-muted-foreground shadow-xs " <>
          "transition-shadow disabled:cursor-not-allowed disabled:opacity-50 " <>
          "aria-invalid:border-destructive aria-invalid:ring-destructive/20 " <>
          "checked:border-primary checked:bg-primary " <>
          "data-[indeterminate=true]:border-primary data-[indeterminate=true]:bg-primary " <>
          "dark:bg-input/30 dark:aria-invalid:ring-destructive/40 " <>
          "dark:checked:bg-primary dark:data-[indeterminate=true]:bg-primary"

  @wrapper "relative inline-flex size-4 shrink-0 " <>
             "group-data-[orientation=horizontal]/field:order-first"

  @tick "pointer-events-none absolute inset-0 m-auto hidden size-3.5 text-primary-foreground " <>
          "peer-checked:block"
  @dash "pointer-events-none absolute inset-0 m-auto hidden size-3.5 text-primary-foreground " <>
          "peer-data-[indeterminate=true]:block"

  attr :id, :string, default: nil
  attr :name, :string, doc: "The name the browser sends. With `field`, it comes from the field."

  attr :value, :any,
    doc:
      "The form's value (`true` or `\"true\"` checks the box), or the string a box in a " <>
        "group submits when checked. With `field`, it comes from the field."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:terms]`. Gives id, name, state and `aria-invalid`."

  attr :checked, :any,
    default: nil,
    doc: "The state. When `nil`, it is read from `value`, or from the field's list for a group."

  attr :indeterminate, :boolean,
    default: false,
    doc:
      "Shows a dash and is described as \"Partly selected\". Needs an `id`. The server owns it."

  attr :hidden_input, :boolean,
    default: nil,
    doc:
      "Whether to send `\"false\"` from a hidden input when unchecked. By default it is " <>
        "sent for a single boolean box with a name, and not for a group."

  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil, doc: "Merged after the base classes, on the `input`."

  attr :rest, :global,
    include: ~w(autocomplete form required),
    doc: "Spread on the `input`: `aria-*` (such as `aria-label`), `phx-*`."

  def checkbox(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    # A box in a group has its own `value`, and the field holds the list of the
    # values that are on.
    checked =
      case {assigns.checked, assigns[:value], field.value} do
        {nil, own, list} when is_binary(own) and is_list(list) ->
          own in Enum.map(list, &to_string/1)

        {checked, _own, _list} ->
          checked
      end

    assigns
    |> assign(:field, nil)
    |> assign(:checked, checked)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> if is_list(field.value), do: nil, else: field.value end)
    |> checkbox()
  end

  def checkbox(assigns) do
    name = assigns[:name]
    value = assigns[:value]
    single? = value in [nil, true, false, "true", "false", "on"]

    submitted = if single?, do: "true", else: to_string(value)

    checked =
      cond do
        assigns.indeterminate -> false
        assigns.checked != nil -> assigns.checked
        single? -> value in [true, "true", "on"]
        true -> false
      end

    hidden =
      if assigns.hidden_input == nil, do: single? and name != nil, else: assigns.hidden_input

    if assigns.indeterminate and assigns.id == nil do
      raise ArgumentError,
            "<.checkbox indeterminate> needs an `id`, so the box can be described as \"Partly selected\""
    end

    rest =
      if assigns.indeterminate do
        Map.update(
          assigns.rest,
          :"aria-describedby",
          "#{assigns.id}-mixed",
          &"#{&1} #{assigns.id}-mixed"
        )
      else
        assigns.rest
      end

    assigns =
      assigns
      |> assign(:name, name)
      |> assign(:rest, rest)
      |> assign(:submitted, submitted)
      |> assign(:is_checked, checked)
      |> assign(:hidden, hidden && name != nil)
      |> assign(:classes, cn([@base, assigns.class]))
      |> assign(:wrapper, @wrapper)
      |> assign(:tick, @tick)
      |> assign(:dash, @dash)

    ~H"""
    <span data-slot="checkbox-wrapper" class={@wrapper}>
      <input :if={@hidden} type="hidden" name={@name} value="false" disabled={@disabled} />
      <input
        type="checkbox"
        id={@id}
        name={@name}
        value={@submitted}
        checked={@is_checked}
        disabled={@disabled}
        data-slot="checkbox"
        data-indeterminate={@indeterminate && "true"}
        class={@classes}
        {@rest}
      />
      <.icon :if={@indeterminate} name="minus" class={@dash} />
      <.icon :if={!@indeterminate} name="check" class={@tick} />
      <span :if={@indeterminate} id={"#{@id}-mixed"} class="sr-only">
        {dgettext("moja_ui", "Partly selected")}
      </span>
    </span>
    """
  end

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")
end
