defmodule MojaUI.Components.Combobox do
  @moduledoc """
  A button that opens a searchable list of options, filtered in the browser or
  searched on the server.

  Class C. Strategy: ignore. The behaviour (opening, the keyboard, the search
  field, top-layer positioning, the value submitted with a form) comes from
  UI SDK's `ui-combobox`, with its input inside the popup; the shape is
  shadcn/ui's combobox: a `popover` opened by a button, holding a `command`
  (a search field above the list).

  Static options are filtered in the browser:

      <.combobox id="fruit" name="fruit" label="Fruit"
        options={[{"Apple", "apple"}, {"Banana", "banana"}]} />

  With `on_search`, the server searches. Each query is pushed after `debounce`
  ms without typing, as `%{"id" => id, "q" => query, "seq" => n}`. The server
  answers by assigning `items` with the same `seq`; a reply older than the
  last one shown is dropped, so the list always ends on the results for the
  last query typed:

      <.combobox id="person" field={@form[:person]} on_search="search"
        items={@results} value_label={@person_label} />

      def handle_event("search", %{"q" => q, "seq" => seq}, socket) do
        {:noreply, assign(socket, :results, %{seq: seq, items: People.search(q)})}
      end

  `items` is `%{seq: n, items: [...]}`, or a plain list for the first results.
  Each item is `{label, value}` or a map with `:label` and `:value`. A value
  whose item is not in the current results shows `value_label`.

  `options` takes what `Phoenix.HTML.Form.options_for_select/2` takes, groups
  included. Values are compared as strings. An option whose value is `""`
  (`{"All", ""}`) is a choice like the others, as in `select`. With `multiple`, the value is a
  list, choosing an option toggles it and keeps the list open, and the form
  receives `name[]`.

  In a form, pass `field={@form[:fruit]}`, or put the combobox in a `<.field>`
  and spread its attributes. The combobox is a form-associated element, so
  `phx-change` and submit receive its value with no hook; the search field's
  own typing never reaches `phx-change`. With `on_change`, the server is also
  sent `%{"id" => id, "value" => value}`.

  The server owns the value. A new `value` reaches the open page through
  `data-moja-value` and is not sent back. The inside is rendered once and then
  left to UI SDK (`phx-update="ignore"`), so the typed query, the open list
  and the focus survive every patch. Errors and the description reach the
  button through `data-moja-invalid` and `data-moja-describedby`, without a
  remount. When `options`, the texts, `name`, `multiple` or `disabled` change,
  the wrapper's id changes and the combobox mounts again.

  `Phoenix.LiveViewTest`'s `form/3` does not see the combobox, because it is a
  custom element. Send its value with `MojaUI.Test.change_value/4`.

  ## Keyboard

  Pattern: Combobox

  | Key | Action |
  |---|---|
  | `Enter`, `Space`, `ArrowDown` | On the button: opens the list and moves focus to the search field |
  | Printable characters | In the search field: filters the list, or searches on the server |
  | `ArrowDown`, `ArrowUp` | In the search field: moves the highlight to the next or the previous option; focus stays in the field |
  | `Home`, `End` | In the search field: moves the highlight to the first or the last option |
  | `Enter` | In the search field: chooses the highlighted option, closes the list and returns focus to the button |
  | `Escape` | Closes the list without choosing and returns focus to the button |
  | `Tab` | Closes the list without choosing and moves focus on |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.SDK, only: [sdk_root: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  alias Phoenix.LiveView.JS

  @moja_ui_name "combobox"
  @default_size MojaUI.default(:size, "default")

  # The box of an input and a select trigger (the same height, width, padding,
  # radius and border), as shadcn's combobox button sits beside its inputs.
  # The focus classes are replaced by the one recipe in moja_ui.css.
  @trigger [
    base:
      "flex w-full items-center justify-between gap-2 rounded-md border border-input bg-transparent px-3 py-1 text-sm whitespace-nowrap shadow-xs transition-[color,box-shadow] disabled:cursor-not-allowed disabled:opacity-50 aria-invalid:border-destructive aria-invalid:ring-destructive/20 data-placeholder:text-muted-foreground dark:bg-input/30 dark:hover:bg-input/50 dark:aria-invalid:ring-destructive/40 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
    variants: [size: %{"default" => "h-9", "sm" => "h-8"}],
    defaults: [size: @default_size]
  ]

  # shadcn's PopoverContent with `p-0` around a Command, as wide as the button
  # (`--anchor-width`), and as tall as the room below it.
  @content_class "z-50 m-0 flex max-h-(--available-height) w-(--anchor-width) flex-col overflow-hidden rounded-md border bg-popover p-0 text-popover-foreground shadow-md outline-hidden"

  # CommandInput: the row and the field. The row is the field's visible box,
  # so it carries the focus line of a text field (CONVENTIONS, "Focus").
  @search_row_class "flex h-9 shrink-0 items-center gap-2 border-b px-3 has-[input:focus-visible]:border-ring"
  @search_class "flex h-9 w-full min-w-0 rounded-md bg-transparent py-3 text-sm outline-hidden placeholder:text-muted-foreground disabled:cursor-not-allowed disabled:opacity-50"

  # CommandList, with CommandGroup's padding.
  @list_class "max-h-[300px] scroll-py-1 overflow-x-hidden overflow-y-auto p-1 transition-opacity empty:hidden aria-busy:opacity-50"

  # CommandEmpty. UI SDK keeps the part in the page and marks it
  # `data-empty` while nothing matches; `data-loading` while a search runs.
  # While a search runs the status line shows and the last results stay,
  # dimmed (UI SDK sets `aria-busy` on the list).
  @empty_class "hidden py-6 text-center text-sm data-empty:not-data-loading:block"
  @status_class "hidden px-2 pt-2 pb-1 text-center text-sm text-muted-foreground data-loading:block"

  # CommandItem, highlighted by UI SDK's `data-highlighted`.
  @item_class "relative flex cursor-default items-center gap-2 rounded-sm px-2 py-1.5 text-sm outline-hidden select-none data-highlighted:bg-accent data-highlighted:text-accent-foreground data-disabled:pointer-events-none data-disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4"
  @indicator_class "ms-auto flex size-4 items-center justify-center"
  @group_label_class "px-2 py-1.5 text-xs font-medium text-muted-foreground"

  @doc """
  The combobox. See the moduledoc.
  """
  attr :id, :string,
    required: true,
    doc:
      "The id of the combobox element. A `<label for>` with this id names it. " <>
        "The wrapper's id is derived from it; the button is `<id>-trigger`."

  attr :field, Phoenix.HTML.FormField,
    default: nil,
    doc: "A form field (`@form[:person]`): gives the name, the value and the errors."

  attr :name, :string, default: nil, doc: "The name the value submits under."

  attr :value, :any,
    default: nil,
    doc: "The selected value: a string or an atom, `nil` for none; a list with `multiple`."

  attr :value_label, :string,
    default: nil,
    doc: "The label of `value` when its item is not among `options` or `items`."

  attr :options, :list,
    default: [],
    doc:
      "Options filtered in the browser, as `Phoenix.HTML.Form.options_for_select/2` takes them."

  attr :items, :any,
    default: nil,
    doc:
      "Server results: `%{seq: n, items: [...]}` with the `seq` of the search it answers, " <>
        "or a list for the first results. Items are `{label, value}` or maps."

  attr :on_search, :any,
    default: nil,
    doc:
      ~s(An event name or a `%JS{}`; receives `%{"id" => id, "q" => query, "seq" => n}`. ) <>
        "With it, the server filters and the browser does not."

  attr :debounce, :integer, default: 250, doc: "Milliseconds without typing before a search."

  attr :placeholder, :string,
    default: nil,
    doc:
      ~s(Shown on the button while nothing is chosen. Defaults to the translated "Select an option".)

  attr :search_placeholder, :string,
    default: nil,
    doc: ~s(Shown in the empty search field. Defaults to the translated "Search…".)

  attr :empty_text, :string,
    default: nil,
    doc: ~s(Shown when nothing matches. Defaults to the translated "No results".)

  attr :label, :string,
    default: nil,
    doc:
      "The accessible name, read by screen readers and not shown. Leave it out when a " <>
        "visible `<label for>` names the combobox."

  attr :size, :string, default: @default_size, values: ~w(default sm)
  attr :multiple, :boolean, default: false, doc: "Several values; the value is a list."
  attr :disabled, :boolean, default: false
  attr :required, :boolean, default: false

  attr :"aria-describedby", :string,
    default: nil,
    doc: "Ids of the text that describes the combobox (`<.field>` passes it)."

  attr :"aria-invalid", :any,
    default: nil,
    doc: ~s[`"true"` while an error shows (`<.field>` passes it).]

  attr :on_change, :any,
    default: nil,
    doc: ~s(An event name or a `%JS{}`; receives `%{"id" => id, "value" => value}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change` and `on_search`."
  attr :class, :any, default: nil, doc: "Merged into the button's classes."
  attr :content_class, :any, default: nil, doc: "Merged into the popup's classes."
  attr :rest, :global, doc: "Spread on the wrapper."

  def combobox(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, if(is_nil(assigns.value), do: field.value, else: assigns.value))
    |> assign(:"aria-invalid", assigns[:"aria-invalid"] || (errors != [] && "true") || nil)
    |> render_combobox()
  end

  def combobox(assigns), do: render_combobox(assigns)

  defp render_combobox(assigns) do
    options = normalize_options(assigns.options)
    multiple = assigns.multiple
    value = normalize_value(assigns.value, multiple) || empty_option(options)
    search? = not is_nil(assigns.on_search)
    payload = normalize_items(assigns.items)
    texts = texts(assigns)
    labels = labels(options, payload && payload[:items], value, assigns.value_label)
    name = if multiple and assigns.name, do: assigns.name <> "[]", else: assigns.name

    # Everything rendered inside the ignored wrapper. When it changes, the
    # wrapper gets a new DOM id and LiveView mounts the combobox again. The
    # error state and the description are not in it: they reach the button
    # through data attributes, so a validation never closes the list or
    # takes the focus away.
    remount =
      {options, texts, assigns.label, name, assigns.size, multiple, assigns.disabled,
       assigns.required, search?, assigns.class, assigns.content_class}

    assigns =
      assigns
      |> assign(:remount, remount)
      |> assign(:options, options)
      |> assign(:value, value)
      |> assign(:search?, search?)
      |> assign(:payload, payload)
      |> assign(:texts, texts)
      |> assign(
        :encoded_texts,
        JSON.encode!(Map.take(texts, ~w(results one_result no_results loading)))
      )
      |> assign(:shown, Map.get(labels, :shown))
      |> assign(:server_label, if(is_binary(value), do: Map.get(labels, :shown)))
      |> assign(:name, name)
      |> assign(:default_value, default_value(value))
      |> assign(:on_search_js, to_js(assigns.on_search, assigns.target))
      |> assign(:trigger_class, cn([variants(@trigger, assigns), assigns.class]))
      |> assign(:content_classes, cn([@content_class, assigns.content_class]))
      |> assign(:invalid, if(assigns[:"aria-invalid"] in [true, "true"], do: "true"))
      |> assign(:describedby, assigns[:"aria-describedby"])
      |> assign(:classes, %{
        search_row: @search_row_class,
        search: @search_class,
        list: @list_class,
        empty: @empty_class,
        status: @status_class,
        item: @item_class,
        indicator: @indicator_class,
        group_label: @group_label_class
      })

    ~H"""
    <.sdk_root
      id={@id}
      remount={@remount}
      strategy="ignore"
      value={@value}
      items={@payload}
      on_change={@on_change}
      target={@target}
      data-moja-combobox
      data-moja-text={@encoded_texts}
      data-moja-value-label={@server_label}
      data-moja-on-search={@on_search_js}
      data-moja-debounce={@search? && to_string(@debounce)}
      data-moja-invalid={@invalid || "false"}
      data-moja-describedby={@describedby || ""}
      {@rest}
    >
      <ui-combobox
        data-moja-el
        id={@id}
        name={@name}
        default-value={@default_value}
        filter={if @search?, do: "false", else: "contains"}
        auto-highlight
        multiple={@multiple}
        disabled={@disabled}
        required={@required}
      >
        <ui-combobox-label :if={@label} id={"#{@id}-label"} class="sr-only">
          {@label}
        </ui-combobox-label>
        <ui-combobox-trigger>
          <button
            type="button"
            id={"#{@id}-trigger"}
            data-size={@size}
            data-placeholder={is_nil(@shown)}
            aria-labelledby={"#{@id}-label #{@id}-trigger"}
            aria-invalid={@invalid}
            aria-describedby={@describedby}
            disabled={@disabled}
            class={@trigger_class}
          >
            <span data-moja-combobox-value class="truncate">{@shown || @texts["placeholder"]}</span>
            <.icon name="chevrons-up-down" class="size-4 opacity-50" />
          </button>
        </ui-combobox-trigger>
        <ui-combobox-content
          id={"#{@id}-content"}
          anchor={"##{@id}-trigger"}
          side="bottom"
          align="start"
          side-offset="4"
          hidden
          class={@content_classes}
        >
          <div data-slot="command-input-wrapper" class={@classes.search_row}>
            <.icon name="search" class="size-4 opacity-50" />
            <ui-combobox-input class="contents">
              <input
                id={"#{@id}-search"}
                data-slot="command-input"
                type="text"
                autocomplete="off"
                autofocus
                aria-labelledby={"#{@id}-label"}
                aria-label={@texts["search_label"]}
                placeholder={@texts["search_placeholder"]}
                class={@classes.search}
              />
            </ui-combobox-input>
          </div>
          <ui-combobox-status :if={@search?} id={"#{@id}-status"} class={@classes.status}>
            {@texts["loading"]}
          </ui-combobox-status>
          <ui-combobox-empty id={"#{@id}-empty"} class={@classes.empty}>
            {@texts["no_results"]}
          </ui-combobox-empty>
          <ui-combobox-list id={"#{@id}-list"} class={@classes.list}>
            <%= for entry <- @options do %>
              <%= case entry do %>
                <% {:group, label, items} -> %>
                  <ui-combobox-group>
                    <ui-combobox-group-label class={@classes.group_label}>
                      {label}
                    </ui-combobox-group-label>
                    <.combobox_item
                      :for={{:item, item_label, item_value, disabled} <- items}
                      value={item_value}
                      label={item_label}
                      disabled={disabled}
                    />
                  </ui-combobox-group>
                <% {:item, label, item_value, disabled} -> %>
                  <.combobox_item value={item_value} label={label} disabled={disabled} />
              <% end %>
            <% end %>
          </ui-combobox-list>
        </ui-combobox-content>
        <template :if={@search?}>
          <ui-combobox-item class={@classes.item}>
            <ui-combobox-item-indicator class={@classes.indicator}>
              <.icon name="check" class="size-4" />
            </ui-combobox-item-indicator>
          </ui-combobox-item>
        </template>
      </ui-combobox>
    </.sdk_root>
    """
  end

  attr :value, :string, required: true
  attr :label, :string, required: true
  attr :disabled, :boolean, default: false

  defp combobox_item(assigns) do
    assigns =
      assigns
      |> assign(:item_class, @item_class)
      |> assign(:indicator_class, @indicator_class)

    ~H"""
    <ui-combobox-item value={@value} label={@label} disabled={@disabled} class={@item_class}>
      {@label}
      <ui-combobox-item-indicator class={@indicator_class}>
        <.icon name="check" class="size-4" />
      </ui-combobox-item-indicator>
    </ui-combobox-item>
    """
  end

  # --- Text ---------------------------------------------------------------------

  defp texts(assigns) do
    %{
      "placeholder" => assigns.placeholder || dgettext("moja_ui", "Select an option"),
      "search_placeholder" => assigns.search_placeholder || dgettext("moja_ui", "Search…"),
      "search_label" =>
        assigns.label || assigns.search_placeholder || dgettext("moja_ui", "Search…"),
      "no_results" => assigns.empty_text || dgettext("moja_ui", "No results"),
      "loading" => dgettext("moja_ui", "Loading"),
      "one_result" => dgettext("moja_ui", "1 result"),
      # The runtime puts the count in place of {count}.
      "results" => dgettext("moja_ui", "%{count} results", count: "{count}")
    }
  end

  # --- Options and items ----------------------------------------------------------

  @doc false
  # Options in the shapes `Phoenix.HTML.Form.options_for_select/2` takes, as
  # `{:item, label, value, disabled}` and `{:group, label, [item]}`, with
  # labels and values as strings.
  @spec normalize_options(list()) :: list()
  def normalize_options(options) when is_list(options) do
    Enum.map(options, fn
      {group, items} when is_list(items) ->
        {:group, to_string(group), Enum.map(items, &option/1)}

      option ->
        option(option)
    end)
  end

  defp option({label, value}), do: {:item, to_string(label), to_string(value), false}

  defp option(%{} = map) do
    label = Map.get(map, :key, Map.get(map, "key", Map.get(map, :label, Map.get(map, "label"))))
    value = Map.get(map, :value, Map.get(map, "value", label))
    disabled = Map.get(map, :disabled, Map.get(map, "disabled", false))
    {:item, to_string(label), to_string(value), disabled == true}
  end

  defp option(list) when is_list(list) do
    if list != [] and Keyword.keyword?(list) and Keyword.has_key?(list, :key) do
      option(Map.new(list))
    else
      bad_option!(list)
    end
  end

  defp option(value) when is_binary(value) or is_atom(value) or is_number(value),
    do: {:item, to_string(value), to_string(value), false}

  defp option(other), do: bad_option!(other)

  defp bad_option!(other) do
    raise ArgumentError,
          "combobox expects an option as {label, value}, a string, an atom, a map or a " <>
            "keyword list with :key and :value, got: #{inspect(other)}"
  end

  @doc false
  # Server results as UI SDK's list data: `%{seq: n, items: [%{value, label}]}`.
  @spec normalize_items(nil | list() | map()) :: nil | map()
  def normalize_items(nil), do: nil
  def normalize_items(items) when is_list(items), do: %{items: Enum.map(items, &data_item/1)}

  def normalize_items(%{} = payload) do
    items = Map.get(payload, :items, Map.get(payload, "items", []))
    seq = Map.get(payload, :seq, Map.get(payload, "seq"))
    data = %{items: Enum.map(items, &data_item/1)}
    if is_nil(seq), do: data, else: Map.put(data, :seq, seq)
  end

  defp data_item(item) do
    case option(item) do
      {:item, label, value, true} -> %{value: value, label: label, disabled: true}
      {:item, label, value, false} -> %{value: value, label: label}
    end
  end

  defp normalize_value(value, true) when is_list(value),
    do: Enum.map(value, &to_string/1)

  defp normalize_value(nil, true), do: []
  defp normalize_value(value, true), do: [normalize_value(value, false)] |> Enum.reject(&is_nil/1)
  defp normalize_value(nil, false), do: nil
  defp normalize_value("", false), do: nil
  defp normalize_value(value, false) when is_binary(value), do: value

  defp normalize_value(value, false) when is_atom(value) or is_number(value),
    do: to_string(value)

  defp normalize_value(other, false) do
    raise ArgumentError,
          "combobox expects value as a string, an atom or a number (a list with multiple), " <>
            "got: #{inspect(other)}"
  end

  defp default_value(nil), do: nil
  defp default_value(list) when is_list(list), do: Enum.join(list, ", ")
  defp default_value(value), do: value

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

  # The label the button shows for the value, from the options, the items or
  # `value_label`.
  defp labels(options, items, value, value_label) do
    known =
      options
      |> flat_items()
      |> Map.new(fn {:item, label, v, _} -> {v, label} end)
      |> Map.merge(Map.new(items || [], &{&1.value, &1.label}))

    shown =
      case value do
        nil -> nil
        [] -> nil
        list when is_list(list) -> Enum.map_join(list, ", ", &Map.get(known, &1, &1))
        v -> Map.get(known, v) || value_label || v
      end

    %{shown: shown}
  end

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)

  defp to_js(other, _target) do
    raise ArgumentError,
          "combobox expects on_search as an event name or a %JS{}, got: #{inspect(other)}"
  end
end
