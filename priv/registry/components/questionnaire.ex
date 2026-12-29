defmodule MojaUI.Components.Questionnaire do
  @moduledoc """
  A short series of questions, asked one step at a time.

  Markup plus a colocated hook (`phx-hook=".Questionnaire"`), no UI SDK.

      <.questionnaire
        id="setup"
        for={@form}
        step={@step}
        on_change="change"
        on_step="step"
        on_submit="save"
      >
        <:question
          field={:role}
          title="What do you do?"
          options={[{"Design", "design"}, {"Build", "build"}]}
          required
        />
        <:question field={:tools} type="multiple" title="Which tools?" options={@tools} />
        <:question field={:notes} type="text" title="Anything else?" />
      </.questionnaire>

  `progress="bar"` draws a bar that moves with the step beside its "Question 2 of 5", and
  `animate` lets each question rise into its place as it comes.

  ## The answers are form fields

  The component is one `<form>`. Every question stays in the page, and the ones
  that are not on screen are `hidden`, so each event carries all the answers. A
  `single` question sends a string, `multiple` a list, `text` a string. A
  question without an answer sends `""` (`[""]` for `multiple`, which Ecto's
  `cast/4` turns into an empty list).

  ## The server holds the step

  `step` counts from 1 and the component never changes it by itself:

  - `on_change` is the form's `phx-change`. Store the answers.
  - `on_step` asks for another step: `%{"step" => "2"}`. Next sends the answers
    with it, so check the current one there and keep the step when it is wrong.
    Previous and Skip send no answers, and Skip adds `"skip" => "role"`, the
    field to clear.
  - `on_submit` is the last step's submit, with all the answers.

  After a lost connection LiveView sends the form back through `on_step`, with
  the answers and the step the person was on. A handler that stores the answers
  when they are there and then sets the step needs no code for a reconnect:

      def handle_event("step", %{"step" => step} = params, socket) do
        answers = Map.get(params, "setup", socket.assigns.form.params)
        {:noreply, assign(socket, form: to_form(answers, as: "setup"), step: String.to_integer(step))}
      end

  Store the answers as they came, do not merge them into the old ones: a change
  marks untouched fields with `_unused_` keys, and one left behind hides an error.

  A `required` question has no Skip button. The server decides what a missing
  answer means: give the form an error for the field, and the question shows it.

  After a step the hook moves focus to the new question, so a screen reader
  reads its number, title and description.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Tab`, `Shift+Tab` | Moves between the question's answers and the buttons |
  | `ArrowDown`, `ArrowUp` | Moves to another answer and chooses it, in a `single` question |
  | `Space` | Chooses the focused answer, or removes it in a `multiple` question |
  | `Enter` | On a choice, goes to the next question, or submits the last one. In a `text` question, starts a new line |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Checkbox, only: [checkbox: 1]
  import MojaUI.Components.Progress, only: [progress: 1]
  import MojaUI.Components.RadioGroup, only: [radio_group_item: 1]
  import MojaUI.Components.Textarea, only: [textarea: 1]

  @moja_ui_name "questionnaire"
  @gettext_backend MojaUI.Host.Gettext

  # The shadcn/ui `questionnaire` registry item, in new-york v4 shapes: choices are
  # `rounded-md`, the checked state comes from the native input (`has-checked:`),
  # and the box and the dot are our own `checkbox` and `radio_group_item`, which
  # carry the focus outline.
  @choice "flex min-h-11 cursor-pointer items-start gap-2.5 rounded-md border border-input " <>
            "bg-transparent px-3 py-2.5 text-start text-sm transition-colors select-none " <>
            "hover:bg-muted/50 has-checked:border-primary/40 has-checked:bg-muted " <>
            "has-aria-invalid:border-destructive dark:bg-input/20 dark:has-checked:bg-muted"

  attr :id, :string, required: true, doc: "The form's id. The ids of the parts derive from it."

  attr :for, Phoenix.HTML.Form,
    required: true,
    doc: "The form that holds the answers, from `to_form/2`."

  attr :step, :integer, default: 1, doc: "The question on screen, from 1. The server owns it."
  attr :on_change, :any, required: true, doc: "`phx-change` of the form: an answer changed."

  attr :on_step, :string,
    required: true,
    doc:
      "Event name for Next, Previous and Skip, and for LiveView's form recovery " <>
        "after a reconnect. Receives `step`, the step asked for."

  attr :on_submit, :any, required: true, doc: "`phx-submit` of the last step."
  attr :target, :any, default: nil, doc: "`phx-target` for the three events."

  attr :progress, :string,
    default: "text",
    values: ~w(text bar),
    doc: "How far one is: in words, or in words with a bar."

  attr :animate, :boolean, default: false, doc: "Each question rises into its place."

  attr :submit_label, :string,
    default: nil,
    doc: "The last step's button. Defaults to the translated word for \"Submit\"."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :question, required: true, doc: "One step." do
    attr :field, :atom, required: true, doc: "The form field that holds the answer."
    attr :title, :string, required: true, doc: "The question."
    attr :description, :string, doc: "Help text under the question."
    attr :type, :string, values: ~w(single multiple text), doc: "Defaults to `single`."

    attr :options, :list,
      doc:
        "The answers to choose from: `{label, value}` pairs, or maps with `label`, `value` " <>
          "and an optional `description`."

    attr :placeholder, :string, doc: "For a `text` question."
    attr :required, :boolean, doc: "Takes the Skip button away."
  end

  def questionnaire(assigns) do
    total = length(assigns.question)
    step = assigns.step |> max(1) |> min(total)

    questions =
      assigns.question
      |> Enum.with_index(1)
      |> Enum.map(fn {slot, number} -> question(slot, number, assigns) end)

    assigns =
      assigns
      |> assign(total: total, step: step, questions: questions)
      |> assign(:current, Enum.at(questions, step - 1))
      |> assign(:last, step == total)

    ~H"""
    <.form
      for={@for}
      id={@id}
      phx-hook=".Questionnaire"
      phx-change={@on_change}
      phx-submit={if @last, do: @on_submit, else: next(@on_step, @step)}
      phx-auto-recover={@on_step}
      phx-target={@target}
      data-slot="questionnaire"
      data-step={@step}
      class={cn(["flex w-full min-w-0 flex-col gap-4", @class])}
      {@rest}
    >
      <%!-- The step travels with the answers, so form recovery brings it back. --%>
      <input type="hidden" name="step" value={@step} />
      <p
        id={"#{@id}-progress"}
        data-slot="questionnaire-progress"
        class="min-h-[1lh] w-fit min-w-[14ch] text-xs font-medium text-muted-foreground tabular-nums"
      >
        {dgettext("moja_ui", "Question %{step} of %{total}", step: @step, total: @total)}
      </p>
      <%!-- The words above say the same, so the bar is only for the eye. --%>
      <div :if={@progress == "bar"} aria-hidden="true" data-slot="questionnaire-bar">
        <.progress
          value={@step}
          max={@total}
          size="sm"
          label={dgettext("moja_ui", "Question %{step} of %{total}", step: @step, total: @total)}
        />
      </div>
      <fieldset
        :for={q <- @questions}
        id={q.id}
        hidden={q.number != @step}
        tabindex="-1"
        aria-describedby={"#{@id}-progress#{q.description && " #{q.id}-description"}"}
        data-slot="questionnaire-item"
        class={["min-w-0 border-0 p-0", @animate && "animate-enter"]}
      >
        <legend
          data-slot="questionnaire-title"
          class="text-base leading-snug font-medium text-pretty"
        >
          {q.title}
        </legend>
        <p
          :if={q.description}
          id={"#{q.id}-description"}
          data-slot="questionnaire-description"
          class="mt-1 text-sm text-pretty text-muted-foreground"
        >
          {q.description}
        </p>
        <.textarea
          :if={q.type == "text"}
          id={"#{q.id}-input"}
          name={q.field.name}
          value={q.field.value}
          placeholder={q.placeholder}
          aria-label={q.title}
          aria-invalid={q.errors != [] && "true"}
          aria-describedby={q.errors != [] && "#{q.id}-error"}
          data-slot="questionnaire-input"
          class="mt-4"
        />
        <div
          :if={q.type != "text"}
          data-slot="questionnaire-choices"
          class="mt-4 grid min-w-0 gap-2"
        >
          <input type="hidden" name={q.name} value="" />
          <label
            :for={{option, index} <- Enum.with_index(q.options)}
            data-slot="questionnaire-choice"
            class={choice_class()}
          >
            <.radio_group_item
              :if={q.type == "single"}
              id={"#{q.id}-#{index}"}
              name={q.name}
              value={option.value}
              checked={option.value in q.chosen}
              invalid={q.errors != []}
              aria-describedby={q.errors != [] && "#{q.id}-error"}
            />
            <.checkbox
              :if={q.type == "multiple"}
              id={"#{q.id}-#{index}"}
              name={q.name}
              value={option.value}
              checked={option.value in q.chosen}
              hidden_input={false}
              class="mt-px"
              aria-invalid={q.errors != [] && "true"}
              aria-describedby={q.errors != [] && "#{q.id}-error"}
            />
            <span
              data-slot="questionnaire-choice-label"
              class="flex min-w-0 flex-1 flex-col gap-0.5 leading-snug"
            >
              {option.label}
              <span
                :if={option.description}
                data-slot="questionnaire-choice-description"
                class="text-muted-foreground"
              >
                {option.description}
              </span>
            </span>
          </label>
        </div>
        <p
          :if={q.errors != []}
          id={"#{q.id}-error"}
          role="alert"
          data-slot="questionnaire-error"
          class="mt-2 text-sm text-destructive"
        >
          {Enum.join(q.errors, " ")}
        </p>
      </fieldset>
      <div
        data-slot="questionnaire-actions"
        class="flex w-full items-center gap-2"
      >
        <.button
          :if={@step > 1}
          id={"#{@id}-previous"}
          variant="outline"
          phx-click={@on_step}
          phx-target={@target}
          phx-value-step={@step - 1}
          data-slot="questionnaire-previous"
        >
          {dgettext("moja_ui", "Previous")}
        </.button>
        <.button
          :if={!@last && !@current.required}
          id={"#{@id}-skip"}
          variant="outline"
          phx-click={@on_step}
          phx-target={@target}
          phx-value-step={@step + 1}
          phx-value-skip={@current.field.field}
          data-slot="questionnaire-skip"
          class="ms-auto"
        >
          {dgettext("moja_ui", "Skip")}
        </.button>
        <.button
          id={"#{@id}-next"}
          type="submit"
          data-slot={if @last, do: "questionnaire-submit", else: "questionnaire-next"}
          class={(@last || @current.required) && "ms-auto"}
        >
          {if @last,
            do: @submit_label || dgettext("moja_ui", "Submit"),
            else: dgettext("moja_ui", "Next")}
        </.button>
      </div>
    </.form>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Questionnaire">
      // Moves focus to the new question after a step the person asked for. A
      // step the server changes on its own, or brings back after a reconnect,
      // leaves focus alone.
      export default {
        mounted() {
          this.step = this.el.dataset.step;
          this.asked = false;
          this.el.addEventListener("submit", () => (this.asked = true));
          this.el.addEventListener("input", () => (this.asked = false));
          this.el.addEventListener("click", (event) => {
            if (event.target.closest("button[phx-value-step]")) this.asked = true;
          });
        },
        updated() {
          const step = this.el.dataset.step;
          if (step === this.step) return;
          this.step = step;
          if (!this.asked) return;
          this.asked = false;
          this.el
            .querySelector('[data-slot="questionnaire-item"]:not([hidden])')
            ?.focus();
        },
        disconnected() {
          this.asked = false;
        },
      };
    </script>
    """
  end

  defp choice_class, do: @choice

  # The value of a push wins over the form's own `step`. A `name` on the button
  # would do the same, but LiveView then inserts an input into the form during the
  # submit, and WebKit crashes on that when Enter on a checkbox started it.
  defp next(on_step, step), do: JS.push(on_step, value: %{step: to_string(step + 1)})

  defp question(slot, number, assigns) do
    field = assigns.for[slot.field]
    type = slot[:type] || "single"

    unless type in ~w(single multiple text) do
      raise ArgumentError,
            "<.questionnaire> question #{inspect(slot.field)}: type #{inspect(type)} must be " <>
              "one of single, multiple, text"
    end

    if type != "text" and slot[:options] in [nil, []] do
      raise ArgumentError,
            "<.questionnaire> question #{inspect(slot.field)} is a choice, so it needs `options`"
    end

    %{
      id: "#{assigns.id}-#{slot.field}",
      number: number,
      field: field,
      name: if(type == "multiple", do: field.name <> "[]", else: field.name),
      title: slot.title,
      description: slot[:description],
      type: type,
      placeholder: slot[:placeholder],
      required: slot[:required] || false,
      options: Enum.map(slot[:options] || [], &option/1),
      chosen: field.value |> List.wrap() |> Enum.map(&to_string/1),
      errors:
        if(Phoenix.Component.used_input?(field),
          do: Enum.map(field.errors, &message/1),
          else: []
        )
    }
  end

  defp option({label, value}), do: %{label: label, value: to_string(value), description: nil}

  defp option(%{label: label, value: value} = option),
    do: %{label: label, value: to_string(value), description: option[:description]}

  # As in `field`: an error is a `{message, options}` pair, translated at run time
  # in the host's `errors` domain, or a string the caller has translated.
  defp message(message) when is_binary(message), do: message

  defp message({message, options}) do
    options = Keyword.new(options)
    # Called through a variable, so a host without the gettext dependency
    # compiles this module without an "undefined module" warning.
    gettext = Module.concat(["Gettext"])

    cond do
      not (Code.ensure_loaded?(gettext) and Code.ensure_loaded?(@gettext_backend) and
               function_exported?(@gettext_backend, :__gettext__, 1)) ->
        Enum.reduce(options, message, fn {key, value}, text ->
          if String.contains?(text, "%{#{key}}"),
            do: String.replace(text, "%{#{key}}", to_string(value)),
            else: text
        end)

      count = options[:count] ->
        gettext.dngettext(@gettext_backend, "errors", message, message, count, options)

      true ->
        gettext.dgettext(@gettext_backend, "errors", message, options)
    end
  end
end
