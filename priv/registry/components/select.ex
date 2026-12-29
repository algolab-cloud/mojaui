defmodule MojaUI.Components.Select do
  @moduledoc """
  A button that opens a list of options to choose one from.

  The behaviour (opening, keyboard, typeahead, top-layer positioning, the value
  submitted with a form) comes from UI SDK's `ui-select`; the markup and the
  classes are shadcn/ui's `select`.

  Give the options as data or as parts:

      <.select id="fruit" name="fruit" label="Fruit"
        options={[{"Apple", "apple"}, {"Banana", "banana"}]} />

      <.select id="food" name="food" label="Food">
        <.select_group>
          <.select_label>Fruits</.select_label>
          <.select_item value="apple">Apple</.select_item>
        </.select_group>
        <.select_separator />
        <.select_item value="carrot">Carrot</.select_item>
      </.select>

  `options` takes what `Phoenix.HTML.Form.options_for_select/2` takes:
  `{label, value}` tuples, a keyword list, plain strings or atoms, keyword
  lists or maps with `:key`, `:value` and `:disabled`, and groups written as
  `{"Group", [options]}`. Values are compared as strings. An option whose value
  is `""` (`{"All", ""}`) is a choice like the others: it shows its label while the
  value is `nil` or `""`, and the form sends `""`. With no such option, a select
  with no value shows the placeholder and the form leaves its name out.

  In a form, pass `field={@form[:fruit]}`: the name, the value and the errors
  come from it. The select is a form-associated element, so `phx-change` and
  submit receive its value with no hook. With `on_change`, the server is also
  sent `%{"id" => id, "value" => value}` (`value` is `nil` when cleared).

  After a lost connection the select sends its value again. LiveView's own form
  recovery comes first and cannot read it, so a form with no other kind of field
  gives its `phx-change` event params without the form's name: put
  `phx-auto-recover="ignore"` on such a form.

  The server owns the value. A new `value` reaches the open page through
  `data-moja-value` and is not sent back. The inside is rendered once and then
  left to UI SDK (`phx-update="ignore"`): when `options`, the placeholder or the
  label change, the wrapper's id changes with them and the select mounts again.
  Errors and the description reach the button through `data-moja-invalid` and
  `data-moja-describedby`, so a validation never takes the focus away.
  Items written as parts in the inner block do not mount again; change the select's `id` to show new ones.

  `Phoenix.LiveViewTest`'s `form/3` does not see the select, because it is a
  custom element. Send its value with `MojaUI.Test.change_value/4`:

      change_value(view, "#order-form", "order[fruit]", "apple")

  ## Keyboard

  Pattern: Select-Only Combobox

  | Key | Action |
  |---|---|
  | `Space`, `Enter` | On the button: opens the list and focuses the selected option, or the first one. In the list: chooses the focused option, closes the list and returns focus to the button |
  | `ArrowDown`, `ArrowUp` | On the button: opens the list. In the list: moves to the next or the previous option, skipping disabled ones |
  | `Home`, `End` | In the list: moves to the first or the last option |
  | Printable characters | Typeahead: moves to the next option whose label starts with the typed text. On the closed button, chooses it |
  | `Escape` | Closes the list without choosing and returns focus to the button |
  | `Tab` | Closes the list without choosing and moves focus on |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.SDK, only: [sdk_root: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "select"
  @default_size MojaUI.default(:size, "default")

  # shadcn new-york v4 `SelectTrigger`, in the box of an input (the same
  # height, width, padding, radius and border), with the focus classes
  # replaced by the one recipe in moja_ui.css.
  @trigger [
    base:
      "flex w-full items-center justify-between gap-2 rounded-md border border-input bg-transparent px-3 py-1 text-sm whitespace-nowrap shadow-xs transition-[color,box-shadow] disabled:cursor-not-allowed disabled:opacity-50 aria-invalid:border-destructive aria-invalid:ring-destructive/20 data-placeholder:text-muted-foreground dark:bg-input/30 dark:hover:bg-input/50 dark:aria-invalid:ring-destructive/40 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4 [&_svg:not([class*='text-'])]:text-muted-foreground",
    variants: [size: %{"default" => "h-9", "sm" => "h-8"}],
    defaults: [size: @default_size]
  ]

  # UI SDK fills `ui-select-value` only when it is empty. Until the element is
  # defined (the LiveView has not joined yet), the span after it shows the
  # server's label or the placeholder in its place, and the empty value is
  # hidden: as a third item it would push the text to the middle.
  @value_class "line-clamp-1 flex items-center gap-2 data-placeholder:text-muted-foreground " <>
                 "in-[ui-select:not(:defined)]:hidden"

  # `SelectContent` and its popper viewport: as wide as the trigger
  # (`--anchor-width`, UI SDK's name for Radix's trigger width), never
  # narrower, and as tall as the room below it.
  @content_class "relative z-50 m-0 max-h-(--available-height) min-w-(--anchor-width) origin-(--transform-origin) overflow-x-hidden overflow-y-auto rounded-md border bg-popover p-1 text-popover-foreground shadow-md transition-[opacity,scale] duration-(--motion-fast) ease-enter data-starting-style:scale-95 data-starting-style:opacity-0 data-ending-style:scale-95 data-ending-style:opacity-0"

  @item_class "relative flex w-full cursor-default items-center gap-2 rounded-sm py-1.5 ps-2 pe-8 text-sm outline-hidden select-none data-highlighted:bg-accent data-highlighted:text-accent-foreground data-disabled:pointer-events-none data-disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4 [&_svg:not([class*='text-'])]:text-muted-foreground"

  @indicator_class "absolute end-2 flex size-3.5 items-center justify-center"

  @doc """
  The select. See the moduledoc.
  """
  attr :id, :string,
    required: true,
    doc:
      "The id of the select element. A `<label for>` with this id names it. " <>
        "The wrapper's id is derived from it."

  attr :field, Phoenix.HTML.FormField,
    default: nil,
    doc: "A form field (`@form[:fruit]`): gives the name, the value and the errors."

  attr :name, :string, default: nil, doc: "The name the value submits under."
  attr :value, :any, default: nil, doc: "The selected value. A string or an atom; `nil` for none."

  attr :options, :list,
    default: [],
    doc: "The options, as `Phoenix.HTML.Form.options_for_select/2` takes them."

  attr :placeholder, :string,
    default: nil,
    doc: ~s(Shown while nothing is selected. Defaults to the translated "Select an option".)

  attr :label, :string,
    default: nil,
    doc:
      "The accessible name, read by screen readers and not shown. Leave it out when a visible `<label for>` names the select."

  attr :size, :string, default: @default_size, values: ~w(default sm)

  attr :side, :string,
    default: "bottom",
    values: ~w(top right bottom left),
    doc: "The edge the list opens on. It flips to the other side when there is no room."

  attr :align, :string,
    default: "start",
    values: ~w(start center end),
    doc: "How the list lines up along that edge. `start` and `end` follow the page's direction."

  attr :disabled, :boolean, default: false
  attr :required, :boolean, default: false

  attr :"aria-describedby", :string,
    default: nil,
    doc: "Ids of the text that describes the select (`<.field>` passes it)."

  attr :"aria-invalid", :any,
    default: nil,
    doc: ~s[`"true"` while an error shows (`<.field>` passes it).]

  attr :on_change, :any,
    default: nil,
    doc: ~s(An event name or a `%JS{}`; receives `%{"id" => id, "value" => value}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :class, :any, default: nil, doc: "Merged into the trigger button's classes."
  attr :content_class, :any, default: nil, doc: "Merged into the list's classes."
  attr :rest, :global, doc: "Spread on the wrapper."

  slot :inner_block,
    doc:
      "Parts (`select_item`, `select_group`, `select_label`, `select_separator`), after `options`."

  def select(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, if(is_nil(assigns.value), do: field.value, else: assigns.value))
    |> assign(:"aria-invalid", assigns[:"aria-invalid"] || (errors != [] && "true") || nil)
    |> render_select()
  end

  def select(assigns), do: render_select(assigns)

  defp render_select(assigns) do
    options = normalize_options(assigns.options)
    value = normalize_value(assigns.value) || empty_option(options)
    placeholder = assigns.placeholder || dgettext("moja_ui", "Select an option")

    # Everything rendered inside the ignored wrapper. When it changes, the
    # wrapper gets a new DOM id (sdk_root's `remount`) and LiveView mounts the
    # select again; pushes still carry the logical id (`data-moja-id`). The
    # error state and the description are not in it: they reach the button
    # through data attributes, so a validation keeps the focus where it is.
    remount =
      {options, placeholder, assigns.label, assigns.name, assigns.size, assigns.disabled,
       assigns.required, assigns.class, assigns.content_class}

    assigns =
      assigns
      |> assign(:remount, remount)
      |> assign(:items, options)
      |> assign(:value, value)
      |> assign(:placeholder, placeholder)
      |> assign(:selected_label, selected_label(options, value))
      |> assign(:trigger_class, cn([variants(@trigger, assigns), assigns.class]))
      |> assign(:content_classes, cn([@content_class, assigns.content_class]))
      |> assign(:value_class, @value_class)
      |> assign(:invalid, if(assigns[:"aria-invalid"] in [true, "true"], do: "true"))
      |> assign(:describedby, assigns[:"aria-describedby"])

    ~H"""
    <.sdk_root
      id={@id}
      remount={@remount}
      strategy="ignore"
      value={@value}
      on_change={@on_change}
      target={@target}
      data-moja-select
      data-moja-invalid={@invalid || "false"}
      data-moja-describedby={@describedby || ""}
      {@rest}
    >
      <ui-select
        data-moja-el
        id={@id}
        name={@name}
        default-value={@value}
        placeholder={@placeholder}
        disabled={@disabled}
        required={@required}
      >
        <ui-select-label :if={@label} id={"#{@id}-label"} class="sr-only">{@label}</ui-select-label>
        <ui-select-trigger>
          <button
            type="button"
            id={"#{@id}-trigger"}
            data-size={@size}
            data-placeholder={is_nil(@selected_label)}
            aria-labelledby={@label && "#{@id}-label"}
            aria-invalid={@invalid}
            aria-describedby={@describedby}
            disabled={@disabled}
            class={@trigger_class}
          >
            <ui-select-value class={@value_class}></ui-select-value>
            <%!-- Shown, and the name of a button without a label, until the script arrives. --%>
            <span class="hidden truncate in-[ui-select:not(:defined)]:block">
              {@selected_label || @placeholder}
            </span>
            <.icon name="chevron-down" class="size-4 opacity-50" />
          </button>
        </ui-select-trigger>
        <ui-select-content
          id={"#{@id}-content"}
          side={@side}
          align={@align}
          side-offset="4"
          hidden
          class={@content_classes}
        >
          <%= for entry <- @items do %>
            <%= case entry do %>
              <% {:group, label, items} -> %>
                <.select_group>
                  <.select_label>{label}</.select_label>
                  <.select_item
                    :for={{:item, item_label, item_value, disabled} <- items}
                    value={item_value}
                    disabled={disabled}
                  >
                    {item_label}
                  </.select_item>
                </.select_group>
              <% {:item, label, item_value, disabled} -> %>
                <.select_item value={item_value} disabled={disabled}>{label}</.select_item>
            <% end %>
          <% end %>
          {render_slot(@inner_block)}
        </ui-select-content>
      </ui-select>
    </.sdk_root>
    """
  end

  @doc """
  One option. Its content is the label the trigger shows and typeahead finds;
  set `label` when the content holds more than plain text.
  """
  attr :value, :any, required: true, doc: "What the select's value becomes. Compared as a string."

  attr :label, :string,
    default: nil,
    doc: "The text for the trigger and typeahead, when the content is not plain text."

  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def select_item(assigns) do
    assigns =
      assigns
      |> assign(:value, to_string(assigns.value))
      |> assign(:classes, cn([@item_class, assigns.class]))
      |> assign(:indicator_class, @indicator_class)

    ~H"""
    <ui-select-item
      value={@value}
      label={@label}
      disabled={@disabled}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
      <ui-select-item-indicator class={@indicator_class}>
        <.icon name="check" class="size-4" />
      </ui-select-item-indicator>
    </ui-select-item>
    """
  end

  @doc "A group of options, named by a `select_label` inside it."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def select_group(assigns) do
    ~H"""
    <ui-select-group class={@class} {@rest}>{render_slot(@inner_block)}</ui-select-group>
    """
  end

  @doc "The name of a group, shown above its options."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def select_label(assigns) do
    ~H"""
    <ui-select-group-label class={cn(["px-2 py-1.5 text-xs text-muted-foreground", @class])} {@rest}>
      {render_slot(@inner_block)}
    </ui-select-group-label>
    """
  end

  @doc "A line between options or groups. It is not an option."
  attr :class, :any, default: nil
  attr :rest, :global

  def select_separator(assigns) do
    ~H"""
    <ui-select-separator
      class={cn(["pointer-events-none -mx-1 my-1 h-px bg-border", @class])}
      {@rest}
    />
    """
  end

  # --- Options ---------------------------------------------------------------

  @doc false
  # Options in the shapes `Phoenix.HTML.Form.options_for_select/2` takes, as
  # `{:item, label, value, disabled}` and `{:group, label, [item]}`, with
  # labels and values as strings.
  @spec normalize_options(list()) :: list()
  def normalize_options(options) when is_list(options) do
    Enum.map(options, fn
      {group, items} when is_list(items) ->
        {:group, to_string(group), Enum.map(items, &item/1)}

      option ->
        item(option)
    end)
  end

  defp item({label, value}), do: {:item, to_string(label), to_string(value), false}

  defp item(%{} = map) do
    label = Map.get(map, :key, Map.get(map, "key", Map.get(map, :label, Map.get(map, "label"))))
    value = Map.get(map, :value, Map.get(map, "value", label))
    disabled = Map.get(map, :disabled, Map.get(map, "disabled", false))
    {:item, to_string(label), to_string(value), disabled == true}
  end

  defp item(list) when is_list(list) do
    if option_keyword?(list) do
      item(Map.new(list))
    else
      raise ArgumentError,
            "select expects an option as {label, value}, a string, an atom or a keyword list " <>
              "with :key and :value, got: #{inspect(list)}"
    end
  end

  defp item(value) when is_binary(value) or is_atom(value) or is_number(value) do
    {:item, to_string(value), to_string(value), false}
  end

  defp item(other) do
    raise ArgumentError,
          "select expects an option as {label, value}, a string, an atom or a keyword list " <>
            "with :key and :value, got: #{inspect(other)}"
  end

  # [key: "Admin", value: "admin", disabled: true], as options_for_select/2 takes.
  defp option_keyword?(list) do
    list != [] and Keyword.keyword?(list) and Keyword.has_key?(list, :key) and
      Keyword.has_key?(list, :value)
  end

  defp normalize_value(nil), do: nil
  defp normalize_value(""), do: nil
  defp normalize_value(value) when is_binary(value), do: value
  defp normalize_value(value) when is_atom(value) or is_number(value), do: to_string(value)

  defp normalize_value(other) do
    raise ArgumentError,
          "select expects value as a string, an atom or a number, got: #{inspect(other)}"
  end

  defp selected_label(_options, nil), do: nil

  defp selected_label(options, value) do
    options
    |> flat_items()
    |> Enum.find_value(fn {:item, label, item_value, _} -> if item_value == value, do: label end)
  end

  # `""` when the list has an option for "nothing chosen" (`{"All", ""}`).
  defp empty_option(options) do
    Enum.find_value(flat_items(options), fn {:item, _, value, _} -> if value == "", do: "" end)
  end

  defp flat_items(options) do
    Enum.flat_map(options, fn
      {:group, _label, items} -> items
      item -> [item]
    end)
  end
end
