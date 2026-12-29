defmodule MojaUI.Components.Field do
  @moduledoc """
  A form control with its label, description and error text.

  Markup only, no JavaScript. It names no APG pattern; it wires native elements
  together (`for`, `aria-describedby`, `aria-invalid`).

  `field/1` draws the label (`for` the control's id), the control itself, the
  description under it and the error text under that, and hands the control the
  attributes that tie them together. The caller spreads them:

      <.field :let={c} field={@form[:email]} label="Email" description="We never share it.">
        <.input {c} type="email" autocomplete="email" />
      </.field>

  `c` is a map with `id`, `name`, `value`, `aria-describedby` and `aria-invalid`
  (and `disabled: true` when the field is disabled). `aria-describedby` lists only
  the ids that are on the page: `<id>-description` when there is a description,
  `<id>-error` when an error is shown. `aria-invalid` is `"true"` while an error
  is shown, so the control takes its destructive border.

  `mark` says beside the label that an answer is `required` (a star, read as "required")
  or `optional` (in words). Mark the rarer of the two in a form. It is only the text: pass
  `required` to the control yourself.

  `description_position="above"` puts the description between the label and the control,
  for help that is needed before typing.

  ## Errors

  With `field`, errors show only after the control has been used
  (`Phoenix.Component.used_input?/1`), so a form does not open covered in red.
  `errors` replaces the field's errors and is always shown. An error is a
  `{message, options}` pair, as Ecto and `Phoenix.HTML.FormField` give them, or a
  string that is already translated.

  A pair is translated at render time through the host's Gettext backend, domain
  `errors`: `Gettext.dgettext/4` for a message, `Gettext.dngettext/6` when the
  options carry a `:count`. The installer points this at the host's own backend.
  A message the host has no translation for shows in English.

  On a host without Gettext (`mix moja_ui.init --no-gettext`) there is no
  backend to ask: the message shows in English, with its `%{…}` bindings filled
  in from the options (`%{count}` too), as Gettext would.

  The error is a `role="alert"` block, so a screen reader announces it when it
  appears. Several errors show as a list. With `animate` the text opens over its height,
  so the fields below move down and do not jump; a browser without `@starting-style`
  shows it at once.

  ## Keyboard

  Pattern: none

  No keys of its own. It is not focusable; its control is.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Label, only: [label: 1]

  @moja_ui_name "field"

  @gettext_backend MojaUI.Host.Gettext

  @styles [
    base: "group/field flex w-full data-[invalid=true]:text-destructive",
    variants: [
      orientation: %{
        "vertical" => "flex-col gap-2 [&>*]:w-full [&>.sr-only]:w-auto",
        "horizontal" =>
          "flex-row items-center gap-3 [&>[data-slot=field-label]]:flex-auto " <>
            "has-[>[data-slot=field-content]]:items-start " <>
            "has-[>[data-slot=field-content]]:[&>[role=checkbox],[role=radio]]:mt-px"
      }
    ],
    defaults: [orientation: "vertical"]
  ]

  @label_class "group/field-label peer/field-label flex w-fit gap-2 leading-none " <>
                 "group-data-[disabled=true]/field:opacity-50 " <>
                 "has-[>[data-slot=field]]:w-full has-[>[data-slot=field]]:flex-col " <>
                 "has-[>[data-slot=field]]:rounded-md has-[>[data-slot=field]]:border " <>
                 "[&>*]:data-[slot=field]:p-4 " <>
                 "has-data-[state=checked]:border-primary has-data-[state=checked]:bg-primary/5 " <>
                 "dark:has-data-[state=checked]:bg-primary/10"

  @content_class "group/field-content flex flex-1 flex-col gap-1.5 leading-snug"

  @description_class "text-sm leading-normal font-normal text-muted-foreground " <>
                       "group-has-[[data-orientation=horizontal]]/field:text-balance " <>
                       "last:mt-0 nth-last-2:-mt-1 [[data-variant=legend]+&]:-mt-1.5 " <>
                       "[&>a]:underline [&>a]:underline-offset-4 [&>a:hover]:text-primary"

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:email]`. Gives id, name, value and errors."

  attr :id, :string,
    default: nil,
    doc: "The control's id. Required unless `field` is given. Part ids are derived from it."

  attr :name, :string, doc: "Handed to the control. With `field`, it comes from the field."
  attr :value, :any, doc: "Handed to the control. With `field`, it comes from the field."

  attr :label, :string, required: true, doc: "The visible name of the control."

  attr :description, :string,
    default: nil,
    doc: "Help text under the control. The control's `aria-describedby` names it."

  attr :errors, :list,
    doc:
      "Replaces the field's errors and is always shown: `{message, options}` pairs " <>
        "(translated from the host's `errors` domain) or already-translated strings."

  attr :orientation, :string,
    default: "vertical",
    values: ~w(vertical horizontal),
    doc: "`horizontal` puts the label and text beside the control."

  attr :description_position, :string,
    default: "below",
    values: ~w(below above),
    doc: "`above` puts the description before the control. For the vertical orientation."

  attr :mark, :string,
    default: nil,
    values: [nil, "required", "optional"],
    doc: "Says beside the label that an answer is required or optional."

  attr :animate, :boolean,
    default: false,
    doc: "The error text opens over its height when it appears."

  attr :disabled, :boolean,
    default: false,
    doc: "Dims the label and passes `disabled: true` to the control."

  attr :class, :any, default: nil, doc: "Merged after the base classes, so the caller wins."
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "The control. `:let` receives the map to spread on it."

  def field(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors =
      cond do
        Map.has_key?(assigns, :errors) -> assigns.errors
        Phoenix.Component.used_input?(field) -> field.errors
        true -> []
      end

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:errors, errors)
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> field()
  end

  def field(assigns) do
    id =
      assigns.id ||
        raise ArgumentError,
              "<.field> needs either `field` or `id`, so it can tie its label to the control"

    messages = assigns |> Map.get(:errors, []) |> Enum.map(&message/1) |> Enum.uniq()

    describedby =
      [assigns.description && "#{id}-description", messages != [] && "#{id}-error"]
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    control =
      %{
        id: id,
        name: assigns[:name],
        value: assigns[:value],
        "aria-describedby": if(describedby == "", do: nil, else: describedby),
        "aria-invalid": if(messages == [], do: nil, else: "true")
      }
      |> then(&if(assigns.disabled, do: Map.put(&1, :disabled, true), else: &1))

    assigns =
      assigns
      |> assign(:id, id)
      |> assign(:messages, messages)
      |> assign(:control, control)
      |> assign(:classes, cn([variants(@styles, assigns), assigns.class]))
      |> assign(:label_class, @label_class)
      |> assign(:content_class, @content_class)
      |> assign(:description_class, @description_class)

    ~H"""
    <div
      role="group"
      data-slot="field"
      data-orientation={@orientation}
      data-invalid={@messages != [] && "true"}
      data-disabled={@disabled && "true"}
      class={@classes}
      {@rest}
    >
      <%= if @orientation == "horizontal" do %>
        <div data-slot="field-content" class={@content_class}>
          <.label id={"#{@id}-label"} for={@id} data-slot="field-label" class={@label_class}>
            {@label}<.field_mark :if={@mark} mark={@mark} />
          </.label>
          <.field_description :if={@description} id={"#{@id}-description"} class={@description_class}>
            {@description}
          </.field_description>
          <.field_error
            :if={@messages != []}
            id={"#{@id}-error"}
            messages={@messages}
            animate={@animate}
          />
        </div>
        {render_slot(@inner_block, @control)}
      <% else %>
        <.label id={"#{@id}-label"} for={@id} data-slot="field-label" class={@label_class}>
          {@label}<.field_mark :if={@mark} mark={@mark} />
        </.label>
        <.field_description
          :if={@description && @description_position == "above"}
          id={"#{@id}-description"}
          class={@description_class}
        >
          {@description}
        </.field_description>
        {render_slot(@inner_block, @control)}
        <.field_description
          :if={@description && @description_position == "below"}
          id={"#{@id}-description"}
          class={@description_class}
        >
          {@description}
        </.field_description>
        <.field_error
          :if={@messages != []}
          id={"#{@id}-error"}
          messages={@messages}
          animate={@animate}
        />
      <% end %>
    </div>
    """
  end

  attr :id, :string, required: true
  attr :class, :string, required: true
  slot :inner_block, required: true

  defp field_description(assigns) do
    ~H"""
    <p id={@id} data-slot="field-description" class={@class}>
      {render_slot(@inner_block)}
    </p>
    """
  end

  attr :mark, :string, required: true

  defp field_mark(%{mark: "required"} = assigns) do
    ~H"""
    <span data-slot="field-mark" class="-ms-1 text-destructive">
      <span aria-hidden="true">*</span><span class="sr-only">{dgettext("moja_ui", "(required)")}</span>
    </span>
    """
  end

  defp field_mark(%{mark: "optional"} = assigns) do
    ~H"""
    <span data-slot="field-mark" class="-ms-1 font-normal text-muted-foreground">
      {dgettext("moja_ui", "(optional)")}
    </span>
    """
  end

  attr :id, :string, required: true
  attr :messages, :list, required: true
  attr :animate, :boolean, required: true

  defp field_error(assigns) do
    ~H"""
    <div
      id={@id}
      role="alert"
      data-slot="field-error"
      class={[
        "text-sm font-normal text-destructive",
        @animate &&
          "grid grid-rows-[1fr] transition-[grid-template-rows,opacity] duration-(--motion-base) ease-enter starting:grid-rows-[0fr] starting:opacity-0"
      ]}
    >
      <%= if @animate do %>
        <div class="min-h-0 overflow-hidden"><.error_text messages={@messages} /></div>
      <% else %>
        <.error_text messages={@messages} />
      <% end %>
    </div>
    """
  end

  attr :messages, :list, required: true

  defp error_text(assigns) do
    ~H"""
    <%= case @messages do %>
      <% [one] -> %>
        {one}
      <% many -> %>
        <ul class="ms-4 flex list-disc flex-col gap-1">
          <li :for={message <- many}>{message}</li>
        </ul>
    <% end %>
    """
  end

  # Errors are `{message, options}` pairs from Ecto or `Phoenix.HTML.FormField`,
  # or strings the caller has translated. A pair is translated here, at run time,
  # because the messages are dynamic and cannot be extracted as literals.
  defp message({message, options}) when is_binary(message) do
    options = Keyword.new(options)

    if gettext?() do
      # Called through a variable, so a host without the gettext dependency
      # compiles this module without an "undefined module" warning.
      gettext = gettext_module()

      case Keyword.fetch(options, :count) do
        {:ok, count} ->
          gettext.dngettext(@gettext_backend, "errors", message, message, count, options)

        :error ->
          gettext.dgettext(@gettext_backend, "errors", message, options)
      end
    else
      interpolate(message, options)
    end
  end

  defp message(message) when is_binary(message), do: message

  defp gettext_module, do: Module.concat(["Gettext"])

  # A host without Gettext has no backend module (and maybe no Gettext).
  defp gettext?() do
    Code.ensure_loaded?(gettext_module()) and Code.ensure_loaded?(@gettext_backend) and
      function_exported?(@gettext_backend, :__gettext__, 1)
  end

  # English, with `%{key}` filled from the options; an unknown key stays as written.
  defp interpolate(message, options) do
    Regex.replace(~r/%\{(\w+)\}/, message, fn whole, key ->
      case Enum.find(options, fn {k, _} -> to_string(k) == key end) do
        {_, value} -> to_string(value)
        nil -> whole
      end
    end)
  end
end
